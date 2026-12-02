# PrintPilot

**Your print business. Under control.**

PrintPilot is a Windows desktop application for managing a 3D-printing business. It is designed to become the operating system behind a print farm while merchants keep their existing websites, domains and checkout.

## Current implementation

This revision is a **local-first functional application**, not a connected cloud service. It includes working local records and workflows for:

- Product catalogue with STL / 3MF / OBJ / STEP model file attachments stored in IndexedDB.
- Manual customer order creation, editing, search and status management.
- Printer equipment registration (records only; no live network connection yet).
- Production queue creation from orders, printer assignment and manual job-stage tracking.
- Filament/material inventory with low-stock thresholds.
- Fulfilment records, quality-check stages, carrier and tracking-number fields.
- Customer roll-up from recorded orders and workspace analytics.
- JSON workspace backup export and import.

Records are saved automatically in local browser storage on the computer running the app. Model files are stored separately in IndexedDB.

## Cloud database foundation

An initial PostgreSQL schema with business tenancy and row-level security policies is included at `supabase/migrations/20261201000000_initial_schema.sql`. It is a foundation only; it has not been applied to a Supabase project and the desktop app is not connected to it.

## Not yet connected

These require cloud infrastructure, credentials, hardware testing and provider approval/configuration. The app does not pretend these are live:

- User accounts, cloud database, multi-user collaboration and remote sync.
- Shopify, WooCommerce or custom-store automatic order webhooks.
- Live Bambu Lab / other printer discovery, telemetry, slicing and job submission.
- Shipping label purchasing and carrier tracking.
- Payments, subscriptions, AI features or unattended fulfilment.

## Development

Requirements: Node.js 22+ and npm.

~~~bash
npm install
npm run dev
~~~

Build the Windows installer on Windows:

~~~bash
npm run dist
~~~

## Architecture principles

1. Existing storefronts remain the merchant's customer-facing website.
2. Store integrations authenticate server-to-server; browser snippets never contain private API secrets.
3. Orders are normalized before entering production.
4. Printer credentials remain local and are never exposed to storefront customers.
5. Printer completion is not the same as order completion: quality verification is separate.
6. No production job is sent to a physical printer until a supported device gateway is connected and tested.

## Security and data

Never commit API keys, passwords, printer credentials, customer data or production secrets. Export a workspace backup before clearing local data. Local workspace data is not encrypted or synchronized in this preview; do not use it as the sole record system for a live business.

## Release

The repository includes a GitHub Actions Windows release workflow. A Windows installer has not yet been built or published from this revision.
