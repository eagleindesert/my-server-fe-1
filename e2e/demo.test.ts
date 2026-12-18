import { expect, test } from '@playwright/test';

test('home page has expected h1 without CSP or external network issues', async ({ page }) => {
	const errors: string[] = [];
	const externalRequests: string[] = [];

	page.on('pageerror', (err) => errors.push(err.message));
	page.on('console', (msg) => {
		if (msg.type() === 'error') errors.push(msg.text());
	});
	page.on('request', (req) => {
		const url = new URL(req.url());
		if (url.hostname !== 'localhost' && url.hostname !== '127.0.0.1') {
			externalRequests.push(req.url());
		}
	});

	await page.goto('/');
	await expect(page.locator('h1')).toBeVisible();
	expect(errors).toEqual([]);
	expect(externalRequests).toEqual([]);
});
