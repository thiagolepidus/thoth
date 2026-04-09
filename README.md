<div align="center">
  <img src="https://cdn.thoth.pub/THOTH_ColourPos.png" height="400" />

  <h1>Thoth</h1>

  <p>
    <strong>Open bibliographic metadata management and dissemination system</strong>
  </p>

  <p>
    <a href="https://github.com/thoth-pub/thoth/actions"><img alt="GitHub Workflow" src="https://img.shields.io/github/actions/workflow/status/thoth-pub/thoth/build_test_and_check.yml?branch=master"></a>
    <a href="https://github.com/thoth-pub/thoth/releases"><img alt="Thoth Releases" src="https://img.shields.io/github/release/thoth-pub/thoth.svg?colorB=58839b&maxAge=86400"/></a>
    <a href="https://github.com/thoth-pub/thoth/blob/master/LICENSE"><img alt="License Info" src="https://img.shields.io/github/license/thoth-pub/thoth.svg?colorB=blue"/></a>
  </p>
</div>

## About

**Thoth** (/toʊt, θoʊθ/, Greek Θώθ < Coptic Ⲑⲱⲟⲩⲧ < Egyptian *ḏḥwtj*) is an Open Dissemination System for Open Access books. Written purely in rust, it consists of:

* A [GraphQL API](https://api.thoth.pub), implementing a data model specifically designed for OA books
* A [REST API](https://export.thoth.pub) to export metadata in formats like ONIX, MARC, etc.

For more information about Thoth, its data and metadata formats, and more, see the repo's [wiki](https://github.com/thoth-pub/thoth/wiki). You can also use GraphiQL to [explore the GraphQL API](https://api.thoth.pub/graphiql) (click on "Docs" at the top right), or RapiDoc to [inspect the REST API](https://export.thoth.pub).

## Getting Started

### Running with Docker (full development environment)

This setup runs **everything** inside Docker containers: PostgreSQL, Redis, Zitadel (authentication), the GraphQL API, and the Export API.

#### Config

```sh
git clone https://github.com/thoth-pub/thoth.git
cd thoth
cp .env.dev.example .env.dev  # Edit the credentials in .env.dev if needed
```

#### Build and run

```sh
make docker-dev-build
make docker-dev-up
```

or directly:

```sh
docker compose -f docker-compose.dev.yml build
docker compose -f docker-compose.dev.yml up
```

To stop the services:

```sh
make docker-dev-down
```

Once running, the services will be available at:

| Service | URL |
|---|---|
| GraphQL API | http://localhost:8000 |
| GraphiQL | http://localhost:8000/graphiql |
| Export API | http://localhost:8181 |
| Zitadel | http://localhost:8282 |

### Running with Cargo (hybrid setup)

This setup runs the infrastructure (PostgreSQL, Redis, Zitadel) in Docker, but compiles and runs the Thoth application locally with Cargo.

#### Requirements

- [Rustup](https://rustup.rs/) with the stable toolchain: `rustup default stable`
- `libssl-dev`
- Docker and Docker Compose (for infrastructure services)

#### Config

```sh
git clone https://github.com/thoth-pub/thoth.git
cd thoth
cp .env.example .env  # Edit the credentials in .env
```

#### Start infrastructure services

```sh
make run-db      # PostgreSQL (port 5432)
make run-redis   # Redis (port 6379)
make run-zitadel # Zitadel (port 8282) — requires `make run-zitadel-db` first
```

#### GraphQL API

Runs database migrations and starts the GraphQL API server on port 8000:

```sh
cargo run init
```

#### Export API

Starts the metadata export REST API on port 8181:

```sh
cargo run start export-api
```

### Building with Docker (production)

The Export API URL must be provided at compile time as a build argument:

```sh
docker build \
    --build-arg THOTH_EXPORT_API=https://export.thoth.pub \
    . -t thoth-pub/thoth
```

Then run with the infrastructure services:

```sh
cp .env.example .env  # Edit the credentials in .env
docker compose up
```

## Acknowledgements

Thoth is being developed as part of the [COPIM](https://www.copim.ac.uk) project, an international effort to build community-owned, open systems and infrastructures to enable Open Access book publishing to flourish. COPIM is funded by the [Research England Development (RED) Fund](https://re.ukri.org/funding/our-funds-overview/research-england-development-red-fund/), and [Arcadia](https://www.arcadiafund.org.uk/), a charitable fund of Lisbet Rausing and Peter Baldwin.
