# Bonus - Pulumi AWS EC2 version

This folder implements the same infrastructure as the Terraform version with Pulumi and TypeScript.

## Commands

```bash
npm install
pulumi login
pulumi stack init dev
pulumi config set aws:region us-east-1
pulumi config set stackId student01
pulumi config set ownerName "Tu Nombre"
pulumi preview
pulumi up
```

After deployment, use the `webUrl` output to verify the web page.
