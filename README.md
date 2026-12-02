# PrintPilot

**The operating system behind your 3D printing business.**

PrintPilot is being built as a Windows desktop application for managing 3D-printing operations, with cloud-connected commerce integrations and local printer connectivity.

## Product direction

- One Windows desktop application for business owners.
- Connect existing online stores; PrintPilot does not replace a business's website or checkout.
- Shared order and production engine for all supported store integrations.
- Local wireless printer connectivity through the desktop application.
- Windows installer distributed through GitHub Releases.

## Current status: early preview scaffold

The repository currently contains:
- Electron desktop shell with a React + TypeScript interface.
- Initial dark-green PrintPilot dashboard.
- Secure-by-default Electron renderer settings (context isolation enabled; Node integration disabled).
- Windows NSIS installer configuration.
- GitHub Actions workflow to build and attach a Windows installer when a `v*` tag is pushed.

The app is not yet connected to a live database, store, payment provider, or printer. Dashboard figures are placeholders until real integrations are implemented and tested.

## Development

Requirements: Node.js 22+ and npm.

```bash
npm install
npm run dev
```

Build the Windows installer on Windows:

```bash
npm run dist
```

To publish a release, push a version tag such as `v0.1.0`. GitHub Actions builds the installer and attaches the resulting `.exe` to the GitHub Release.

## Architecture principles

1. Existing storefronts remain the merchant's customer-facing website.
2. Store integrations authenticate server-to-server; browser snippets never contain private API secrets.
3. Orders are normalized into a common PrintPilot format before entering production.
4. Printer credentials remain local and are never exposed to storefront customers.
5. Printer completion does not equal order completion: quality verification is a separate step.

## Security

Never commit API keys, passwords, printer credentials, customer data, or production secrets. Use environment variables for local development and a secure secret store for deployed services.

## License

All rights reserved unless a license is added by the repository owner.
