# Jekyll Hello World

A simple Jekyll site demonstrating the basics of static site generation.

## Getting Started

This Jekyll site is designed to run entirely in containers, so you don't need Ruby installed locally.

### Prerequisites

- Docker or Podman installed
- Make (usually pre-installed on Linux/macOS)

### Quick Start Options

#### Option 1: Custom Container (Recommended)

1. Build and run with Make:
   ```bash
   make dev
   ```
2. Open your browser and visit `http://localhost:4000`

#### Option 2: Quick Start (No Build Required)

1. For immediate development without building a custom image:
   ```bash
   make quick
   ```
2. Open your browser and visit `http://localhost:4000`

### Container-Based Development Commands

#### Main Development Workflow

- `make dev` - Build custom image and run (recommended for regular development)
- `make quick` - Quick start without building custom image
- `make build` - Build the container image
- `make run` - Start the development server
- `make stop` - Stop the development server
- `make restart` - Restart the development server

#### Container Management

- `make help` - Show all available commands
- `make logs` - View live logs
- `make shell` - Open shell in container
- `make status` - Show container status
- `make clean` - Stop container and remove image

#### Jekyll Operations (All Container-Based)

- `make install` - Install dependencies using container
- `make serve` - Serve Jekyll using container
- `make build-site` - Build the Jekyll site using container
- `make bundle ARGS="add plugin-name"` - Run bundle commands
- `make jekyll ARGS="new post 'Title'"` - Run Jekyll commands

## Project Structure

```
├── _config.yml          # Site configuration
├── _layouts/            # Layout templates
│   └── default.html     # Default layout
├── _posts/              # Blog posts
│   └── 2025-08-04-hello-world.md
├── index.md             # Homepage
├── about.md             # About page
├── Gemfile              # Ruby dependencies
├── Dockerfile           # Container build instructions
├── .dockerignore        # Files to ignore in container builds
├── Makefile             # Container management commands
└── README.md            # This file
```

## Writing Content

- Create new posts in the `_posts` directory with the format: `YYYY-MM-DD-title.md`
- Edit `index.md` for the homepage content
- Modify `_config.yml` for site-wide settings

## Customization

- Edit `_layouts/default.html` to change the site layout
- Modify the CSS in the layout file to change styling
- Update `_config.yml` to change site title, description, etc.

## Deployment

This site can be deployed to:

- GitHub Pages (automatically)
- Netlify
- Any static hosting service

Happy Jekyll-ing! 🎉
