# PageKit

This project provides a web server that serves content from Gitea repositories as websites, similar to GitHub Pages. It's built with Python, FastAPI, and designed to run in a Kubernetes environment.

## How it Works

The server works by interpreting the hostname of an incoming HTTP request. For a request to `org-name.pages.yourdomain.com`, the server will look for a repository named `gitea-pages` within the `org-name` organization on your Gitea instance. It then serves the content from that repository.

- **`org-name.pages.yourdomain.com/`** -> Serves `index.html` from the default branch of the `gitea-pages` repository in the `org-name` organization.
- **`org-name.pages.yourdomain.com/about.html`** -> Serves `about.html` from the same repository.
- **Markdown Rendering**: Files with a `.md` extension are automatically converted to HTML. Frontmatter (like a `title`) is extracted and used in the HTML template.
- **Other Files**: Other file types (CSS, JS, images) are streamed directly with the appropriate content type.

## Getting Started

### Prerequisites

- A Gitea instance.
- A Kubernetes cluster with an Ingress controller.
- Docker (or a similar container runtime) for building the image.
- `kubectl` for interacting with your Kubernetes cluster.

### 1. Configuration

The application is configured via environment variables.

- `GITEA_URL`: The full URL to your Gitea instance (e.g., `https://gitea.example.com`).
- `GITEA_TOKEN`: A Gitea API token with at least read-access to the repositories you want to serve.
- `DEFAULT_REPO`: The name of the repository to serve for each organization. Defaults to `gitea-pages`.

### 2. Building the Docker Image

Build the Docker image using the provided `Dockerfile`:

```bash
docker build -t your-registry/gitea-pages:latest .
```

Replace `your-registry/gitea-pages:latest` with the name and tag you want to use for your image. After building, push it to your container registry:

```bash
docker push your-registry/gitea-pages:latest
```

### 3. Deployment to Kubernetes

The `/k8s` directory contains the necessary Kubernetes manifests.

**a. Create a Gitea API Token Secret**

First, create a Kubernetes secret to securely store your Gitea API token:

```bash
kubectl create secret generic gitea-api-secret \
  --from-literal=token='YOUR_GITEA_API_TOKEN'
```

Replace `YOUR_GITEA_API_TOKEN` with your actual token.

**b. Customize the Manifests**

You **must** update the following files:

- **`k8s/deployment.yaml`**:
  - Change `spec.template.spec.containers[0].image` to the name of the Docker image you built.
  - Change `spec.template.spec.containers[0].env[0].value` to your Gitea instance URL.
- **`k8s/ingress.yaml`**:
  - Change `spec.rules[0].host` from `*.pages.yourdomain.com` to use your actual domain.
  - If you're using HTTPS with `cert-manager`, uncomment the `tls` section and adjust the host and secret name.
  - You may need to add annotations specific to your Ingress controller.

**c. Apply the Manifests**

Once customized, apply the manifests to your cluster:

```bash
kubectl apply -f k8s/
```

This will create the Deployment, Service, and Ingress resources.

### 4. DNS Configuration

Create a wildcard DNS CNAME record for `*.pages.yourdomain.com` that points to the external IP address of your Kubernetes Ingress controller.

### 5. Create Content in Gitea

For each organization (e.g., `my-org`), create a public repository named `gitea-pages` (or whatever you set `DEFAULT_REPO` to). Populate it with your website's content (`index.html`, `styles.css`, etc.).

Once DNS has propagated, you should be able to access your site at `http://my-org.pages.yourdomain.com`.
