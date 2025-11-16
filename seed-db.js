#!/usr/bin/env node

import { Pool } from 'pg';
import { faker } from '@faker-js/faker';

// Database configuration from environment variables
// These match the EXTERNAL_DB_* variables in docker-compose.yml
// Script runs from host machine, so uses EXTERNAL_DB_HOST_PORT (mapped host port)
const pool = new Pool({
	host: process.env.EXTERNAL_DB_HOST || 'localhost',
	port: Number(process.env.EXTERNAL_DB_HOST_PORT || 5434),
	database: process.env.EXTERNAL_DB_DATABASE || 'external',
	user: process.env.EXTERNAL_DB_USER || 'external',
	password: process.env.EXTERNAL_DB_PASSWORD || 'external_password',
	max: 10,
});

const CUSTOMER_COUNT = parseInt(process.env.CUSTOMER_COUNT || '1000', 10);
const PRODUCT_COUNT = parseInt(process.env.PRODUCT_COUNT || '50', 10);
const EMPLOYEE_COUNT = parseInt(process.env.EMPLOYEE_COUNT || '20', 10);
const ORDER_COUNT = parseInt(process.env.ORDER_COUNT || '5000', 10);

const ORDER_STATUSES = ['Pending', 'Completed', 'Cancelled', 'Shipped'];
const CUSTOMER_SEGMENTS = ['Premium', 'Standard', 'Basic'];
const DEPARTMENTS = ['Management', 'Sales', 'IT', 'Marketing', 'HR', 'Finance', 'Operations'];
const PRODUCT_CATEGORIES = ['Electronics', 'Accessories', 'Furniture', 'Storage', 'Software', 'Books', 'Clothing'];

async function seedProducts() {
	console.log(`Seeding ${PRODUCT_COUNT} products...`);
	const products = [];
	
	for (let i = 0; i < PRODUCT_COUNT; i++) {
		products.push([
			faker.commerce.productName(),
			faker.helpers.arrayElement(PRODUCT_CATEGORIES),
			parseFloat(faker.commerce.price({ min: 9.99, max: 1999.99, dec: 2 })),
			faker.number.int({ min: 0, max: 500 }),
		]);
	}
	
	const query = `
		INSERT INTO products (name, category, price, stock_quantity)
		SELECT * FROM UNNEST($1::text[], $2::text[], $3::numeric[], $4::int[])
	`;
	
	await pool.query(query, [
		products.map(p => p[0]),
		products.map(p => p[1]),
		products.map(p => p[2]),
		products.map(p => p[3]),
	]);
	
	console.log(`✓ Seeded ${PRODUCT_COUNT} products`);
	return products.length;
}

async function seedCustomers() {
	console.log(`Seeding ${CUSTOMER_COUNT} customers...`);
	const customers = [];
	const emails = new Set();
	
	for (let i = 0; i < CUSTOMER_COUNT; i++) {
		const firstName = faker.person.firstName();
		const lastName = faker.person.lastName();
		let email = faker.internet.email({ firstName, lastName }).toLowerCase();
		
		// Ensure unique emails
		while (emails.has(email)) {
			email = faker.internet.email({ firstName, lastName }).toLowerCase();
		}
		emails.add(email);
		
		customers.push([
			firstName,
			lastName,
			email,
			faker.phone.number(),
			faker.location.city(),
			faker.location.country(),
			faker.date.past({ years: 3 }),
			faker.helpers.arrayElement(CUSTOMER_SEGMENTS),
		]);
	}
	
	const query = `
		INSERT INTO customers (first_name, last_name, email, phone, city, country, registration_date, customer_segment)
		SELECT * FROM UNNEST($1::text[], $2::text[], $3::text[], $4::text[], $5::text[], $6::text[], $7::date[], $8::text[])
	`;
	
	await pool.query(query, [
		customers.map(c => c[0]),
		customers.map(c => c[1]),
		customers.map(c => c[2]),
		customers.map(c => c[3]),
		customers.map(c => c[4]),
		customers.map(c => c[5]),
		customers.map(c => c[6]),
		customers.map(c => c[7]),
	]);
	
	console.log(`✓ Seeded ${CUSTOMER_COUNT} customers`);
	return customers.length;
}

async function seedEmployees() {
	console.log(`Seeding ${EMPLOYEE_COUNT} employees...`);
	const employees = [];
	const emails = new Set();
	const managerIds = [null]; // First employee will be manager
	
	for (let i = 0; i < EMPLOYEE_COUNT; i++) {
		const firstName = faker.person.firstName();
		const lastName = faker.person.lastName();
		let email = faker.internet.email({ firstName, lastName }).toLowerCase();
		
		// Ensure unique emails
		while (emails.has(email)) {
			email = faker.internet.email({ firstName, lastName }).toLowerCase();
		}
		emails.add(email);
		
		const department = faker.helpers.arrayElement(DEPARTMENTS);
		const isManager = i === 0 || (department === 'Management' && Math.random() < 0.3);
		const managerId = isManager ? null : faker.helpers.arrayElement(managerIds.filter(id => id !== null));
		
		employees.push([
			firstName,
			lastName,
			email,
			department,
			parseFloat(faker.finance.amount({ min: 45000, max: 150000, dec: 2 })),
			faker.date.past({ years: 5 }),
			managerId,
		]);
		
		if (isManager) {
			managerIds.push(i + 1); // employee_id will be i+1
		}
	}
	
	const query = `
		INSERT INTO employees (first_name, last_name, email, department, salary, hire_date, manager_id)
		SELECT * FROM UNNEST($1::text[], $2::text[], $3::text[], $4::text[], $5::numeric[], $6::date[], $7::int[])
	`;
	
	await pool.query(query, [
		employees.map(e => e[0]),
		employees.map(e => e[1]),
		employees.map(e => e[2]),
		employees.map(e => e[3]),
		employees.map(e => e[4]),
		employees.map(e => e[5]),
		employees.map(e => e[6]),
	]);
	
	console.log(`✓ Seeded ${EMPLOYEE_COUNT} employees`);
	return employees.length;
}

async function seedOrders() {
	console.log(`Seeding ${ORDER_COUNT} orders...`);
	
	// Get customer and product IDs
	const customerResult = await pool.query('SELECT customer_id FROM customers ORDER BY customer_id');
	const productResult = await pool.query('SELECT product_id, price FROM products ORDER BY product_id');
	
	const customerIds = customerResult.rows.map(r => r.customer_id);
	const products = productResult.rows;
	
	if (customerIds.length === 0) {
		throw new Error('No customers found. Seed customers first.');
	}
	if (products.length === 0) {
		throw new Error('No products found. Seed products first.');
	}
	
	const orders = [];
	const orderItemsByOrder = []; // Track items per order
	
	for (let i = 0; i < ORDER_COUNT; i++) {
		const customerId = faker.helpers.arrayElement(customerIds);
		const orderDate = faker.date.between({
			from: '2023-01-01',
			to: new Date(),
		});
		const status = faker.helpers.arrayElement(ORDER_STATUSES);
		
		// Generate 1-5 items per order
		const itemCount = faker.number.int({ min: 1, max: 5 });
		let totalAmount = 0;
		const items = [];
		
		for (let j = 0; j < itemCount; j++) {
			const product = faker.helpers.arrayElement(products);
			const quantity = faker.number.int({ min: 1, max: 3 });
			const unitPrice = parseFloat(product.price);
			const subtotal = unitPrice * quantity;
			
			items.push({
				product_id: product.product_id,
				quantity,
				unit_price: unitPrice,
			});
			
			totalAmount += subtotal;
		}
		
		const shippingCost = totalAmount > 100 ? 
			parseFloat(faker.finance.amount({ min: 5, max: 50, dec: 2 })) : 
			parseFloat(faker.finance.amount({ min: 0, max: 15, dec: 2 }));
		
		orders.push([
			customerId,
			orderDate,
			status,
			totalAmount,
			shippingCost,
		]);
		
		orderItemsByOrder.push(items);
	}
	
	// Insert orders
	const orderQuery = `
		INSERT INTO orders (customer_id, order_date, status, total_amount, shipping_cost)
		SELECT * FROM UNNEST($1::int[], $2::timestamp[], $3::text[], $4::numeric[], $5::numeric[])
		RETURNING order_id
	`;
	
	const orderResult = await pool.query(orderQuery, [
		orders.map(o => o[0]),
		orders.map(o => o[1]),
		orders.map(o => o[2]),
		orders.map(o => o[3]),
		orders.map(o => o[4]),
	]);
	
	const orderIds = orderResult.rows.map(r => r.order_id);
	
	// Build order items array with correct order_ids
	const allOrderItems = [];
	for (let i = 0; i < orderIds.length; i++) {
		const orderId = orderIds[i];
		const items = orderItemsByOrder[i];
		for (const item of items) {
			allOrderItems.push([
				orderId,
				item.product_id,
				item.quantity,
				item.unit_price,
			]);
		}
	}
	
	// Insert order items
	const itemQuery = `
		INSERT INTO order_items (order_id, product_id, quantity, unit_price)
		SELECT * FROM UNNEST($1::int[], $2::int[], $3::int[], $4::numeric[])
	`;
	
	await pool.query(itemQuery, [
		allOrderItems.map(oi => oi[0]),
		allOrderItems.map(oi => oi[1]),
		allOrderItems.map(oi => oi[2]),
		allOrderItems.map(oi => oi[3]),
	]);
	
	console.log(`✓ Seeded ${ORDER_COUNT} orders with ${allOrderItems.length} order items`);
	return { orders: orders.length, items: allOrderItems.length };
}

async function main() {
	console.log('Starting database seeding with faker...\n');
	
	try {
		// Test connection
		await pool.query('SELECT 1');
		console.log('✓ Database connection successful\n');
		
		// Seed in order (respecting foreign key constraints)
		await seedProducts();
		await seedCustomers();
		await seedEmployees();
		await seedOrders();
		
		console.log('\n✓ Database seeding completed successfully!');
	} catch (error) {
		console.error('\n✗ Error seeding database:', error.message);
		process.exit(1);
	} finally {
		await pool.end();
	}
}

main();

