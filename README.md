# CRM Deals Dashboard

The portfolio dashboard, rebuilt as a real application: deals live in a Postgres
database, and deal analysis comes from Claude rather than from a formula.

- **Frontend** — `public/index.html`, one self-contained file, no build step.
- **API** — three serverless functions in `api/`.
- **Database** — any Postgres. `schema.sql` creates the tables and seeds them.

---

## Setup

You need three things: a database, an Anthropic API key, and somewhere to host.
Budget about 20 minutes.

### 1. Create a database

Any Postgres works. **[Neon](https://neon.tech)** has the smoothest free tier:
sign up, create a project, and copy the connection string it shows you — the one
whose host contains `-pooler`.

> **Use the pooled endpoint.** Serverless functions open a lot of short-lived
> connections. Pointing at the direct (non-pooled) host will exhaust the
> connection limit as soon as more than a handful of people use the app.

Run `schema.sql` against it. In the Neon dashboard, open **SQL Editor**, paste
the file's contents, and run it. That creates both tables and loads the 24
sample deals — delete the `INSERT` block at the bottom first if you'd rather
start empty.

### 2. Get an API key

From [console.anthropic.com](https://console.anthropic.com/settings/keys). You
need billing set up; see **Cost** below for what this actually runs to.

### 3. Deploy

```bash
npm install -g vercel
cd crm-app
vercel
```

Answer the prompts (accept every default). Then add your two secrets:

```bash
vercel env add DATABASE_URL      # paste the pooled connection string
vercel env add ANTHROPIC_API_KEY # paste your sk-ant-... key
vercel --prod
```

Vercel prints your live URL. That's the whole deploy.

### Running it locally

```bash
cd crm-app
npm install
cp .env.example .env    # then fill in both values
vercel dev
```

Opens on `http://localhost:3000`.

---

## What's real and what isn't

Being precise about this matters — it's the difference between a demo you can
describe honestly and one you can't.

### Real

| | |
|---|---|
| **Deals** | Stored in Postgres. Add, edit, import, delete — refresh, and it's all still there. Shared across every visitor and device. |
| **Deal analysis** | A live `claude-opus-5` call per deal. Health score, risk signals, recommended next step, and competitive positioning are the model's actual assessment of that deal's numbers against your pipeline. |
| **Pipeline context** | The model is given real aggregates — open count, total value, average deal size and probability, this deal's rank by value, and other open deals at the same company — computed in SQL at request time. |

### Still synthetic

| | Why |
|---|---|
| **"Who's engaged" heat grid** | There's no activity data to draw it from. Connecting a mail or calendar source is the only honest fix; until then it's illustrative and should be described that way. |
| **"Engagement trend" bars** | Same reason. |
| **The proposal view** | Generated from a hash of the deal, not from a model call. Wiring it to `/api/analyze` is the obvious next step. |
| **Everything behind the sidebar** | Dashboard, Sales, Orders, Reports, Messages, Team, Settings are not built. |

The analysis prompt explicitly forbids the model from inventing activity it
can't see — it won't claim someone stopped replying, because it has no way to
know that. Every risk it reports is tied to a number it was actually given.

### No authentication

Anyone with the URL can read and change every deal, and can spend your API
budget by opening deals. Fine for a portfolio piece behind a link you control.
**Not fine for real customer data** — that needs auth in front of every route in
`api/`.

---

## Cost

Analyses are **cached in the database**, keyed to a fingerprint of the deal's
fields. Opening the same unchanged deal twice costs nothing the second time.
The cache expires by itself when the deal is edited, and **Re-analyse** forces a
fresh call.

So you pay roughly once per deal, plus once per edit. At `claude-opus-5` rates
($5 per million input tokens, $25 per million output), each analysis is a
fraction of a cent. A portfolio piece that a few hundred people click through
will cost you well under a dollar.

To cut it further, lower `effort` in `api/analyze.js` — `medium` is a real
step down in spend and holds up well on a task this size. It's worth testing
both on your own deals rather than taking either as given.

---

## Notes on the code

**The API key is server-side only.** It's read from the environment inside
`api/analyze.js` and never reaches the browser. Don't move it into the frontend
to "simplify" anything — anyone could then read it out of the page source.

**The frontend still works with no backend.** Open `public/index.html` directly
off disk and it runs against the built-in sample data, telling you once that
changes won't save. That's what keeps the file usable as a standalone artifact.

**Analysis failures degrade rather than break.** If the model call fails, the
detail view falls back to the local derivation and marks the timestamp
`unavailable` instead of showing an error page.

**Deletes are real, undo re-inserts.** The UNDO on a delete toast creates the
deal again from its values, so it comes back with a new id. The row really was
gone in between.
