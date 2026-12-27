import { expect, test } from '../../core/fixtures/base.fixture'

test.describe('Placeholder Pages', () => {
  test('should load prompt-repo page', async ({ page }) => {
    await page.goto('/workspace/prompt-repo')
    await expect(page.getByText(/Build, test, and version your prompts/i)).toBeVisible({ timeout: 10000 })
  })

  test('should load custom-pricing page', async ({ page }) => {
    await page.goto('/workspace/custom-pricing')
    await page.waitForLoadState('networkidle')
    await expect(page).toHaveURL(/\/workspace\/custom-pricing(?:\?.*)?$/)
  })

  for (const path of ['alerting', 'guardrails', 'audit-logs', 'cluster', 'adaptive-routing', 'finops', 'governance/rbac']) {
    test(`should have no ${path} page`, async ({ page }) => {
      await page.goto(`/workspace/${path}`)
      await expect(page.getByText(/Page not found/i)).toBeVisible()
    })
  }
})
