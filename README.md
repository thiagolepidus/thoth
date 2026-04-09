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

### Requirements

- [Rustup](https://rustup.rs/)
- Stable Toolchain: `rustup default stable`
- Docker with Compose support
- A PostgreSQL database (included in `docker-compose.yml`)
- `libssl-dev`
- `libpq-dev` (or your platform's PostgreSQL client headers)

### Running the GraphQL API locally

The current development workflow is:

- infrastructure with Docker Compose (`db`, `zitadel-db`, `zitadel`)
- application with Cargo (`cargo run init`)

`Redis` is only required for the export API and cache commands. It is not required to boot the GraphQL API.

#### 1. Clone and configure the project

```sh
git clone https://github.com/thoth-pub/thoth.git
cd thoth
cp .env.example .env
```

Edit `.env` and review the following values:

- `THOTH_GRAPHQL_API=http://localhost:8000`
- `DATABASE_URL=postgres://thoth:thoth@localhost/thoth`
- `ZITADEL_URL=http://localhost:8282`
- `ZITADEL_MASTERKEY=<any long random string>`
- `AWS_ACCESS_KEY_ID=dummy`
- `AWS_SECRET_ACCESS_KEY=dummy`
- `AWS_REGION=us-east-1`

`PRIVATE_KEY` is required by the current GraphQL server startup path and is generated later by `cargo run -- zitadel setup`.

#### 2. Start PostgreSQL

If you want to use the Compose database, uncomment the Docker-specific `DATABASE_URL` and `POSTGRES_*` values in `.env`, then run:

```sh
make run-db
```

If you prefer a local PostgreSQL instance outside Docker, create a matching role and database:

```sql
psql
psql -U postgres
CREATE ROLE thoth SUPERUSER LOGIN PASSWORD 'thoth';
CREATE DATABASE thoth WITH OWNER thoth;
```

Exit the psql command line with:

```\q```

#### 3. Start Zitadel

```sh
make run-zitadel-db
make run-zitadel
```

Open `http://localhost:8282` and complete the initial Zitadel setup. Then create an admin Personal Access Token and add it to `.env` as `THOTH_PAT`.

#### 4. Generate the GraphQL API private key

Run:

```sh
cargo run -- zitadel setup
```

The command prints a `PRIVATE_KEY=...` line. Copy that value into `.env`.

#### 5. Run database migrations and start the GraphQL API

```sh
cargo run init
```

This starts the server on `http://localhost:8000` by default.

Useful endpoints:

- `http://localhost:8000/`
- `http://localhost:8000/graphql`
- `http://localhost:8000/graphiql`
- `http://localhost:8000/schema.graphql`

### Running the export API locally

The export API requires Redis in addition to the GraphQL stack.

```sh
make run-redis
cargo run start export-api
```

### Running with Docker Compose only

`docker-compose.dev.yml` and `make docker-dev` are no longer part of the current repository state. Use the current Compose services directly:

```sh
docker compose up db zitadel-db zitadel redis
```

### Building with Docker

The wasm app needs to know the endpoint the API will be running at compile time, so provide both API URLs as build arguments:

```
docker build \
    --build-arg THOTH_GRAPHQL_API=https://api.thoth.pub \
    --build-arg THOTH_EXPORT_API=https://export.thoth.pub \
    . -t thoth-pub/thoth
```

## Acknowledgements

Thoth is being developed as part of the [COPIM](https://www.copim.ac.uk) project, an international effort to build community-owned, open systems and infrastructures to enable Open Access book publishing to flourish. COPIM is funded by the [Research England Development (RED) Fund](https://re.ukri.org/funding/our-funds-overview/research-england-development-red-fund/), and [Arcadia](https://www.arcadiafund.org.uk/), a charitable fund of Lisbet Rausing and Peter Baldwin.
