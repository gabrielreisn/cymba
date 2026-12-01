# Cymba content quality improvement plan

Reviewed 11 November 2026 against repository commit `53e1d978c04e2a16ae54f9a76630e15d9758697c`, the supplied SEO audit and its saved event evidence, and selected live URLs.

Cymba can materially improve content quality with the existing codebase and product. The first priority is to repair the financial facts and the mechanism that republishes generated ticker text as product claims. Then publish useful feature guides, payment history, and a clear explanation of who operates the app and how financial data is handled.

These changes do not require new ticker pages or restored Search Console access. Search Console should be restored in parallel to measure results. The audit’s 73 overall and 58 content scores are historical toolkit scores; the findings below do not imply a new score or guaranteed ranking gains.

## What the current site contains

| Item | Repository finding | Implication |
| --- | --- | --- |
| Ticker pages | 387 JSON files: 100 Brazilian stocks, 94 FIIs, 97 US ETFs, 96 BDRs | The audit’s 386 count differs from the current workspace. |
| Feature pages | 13 detail pages plus the Recursos hub | The audit’s 14 can reasonably include the hub. |
| Dividend records | 343 pages contain a `lastPayment` record | All 343 need a date-semantics check; this is exposure to the defect, not 343 individually verified false statements. |
| Market data dates | 384 pages dated 28–30 October; three dated 3 November | On 11 November, most snapshots are 12–14 calendar days old. |
| Meta descriptions | 38 lack ending punctuation; examples include genuinely incomplete sentences | Review all 38 rather than assuming every missing period means truncation. |
| Product screenshots | Nine PNGs already exist under `docs/screenshots/` | Useful feature illustrations can start with existing assets, after checking version, branding, and sensitive data. |

The workspace was clean at review. Its branch was 27 commits ahead of `origin/main`, so repository findings should not automatically be treated as identical to deployed production.

## Content defects to address first

### Dividend dates and payment counts

**Confirmed root cause:** `web/scripts/asset-stats.mjs` takes Yahoo dividend event timestamps and stores them as `lastPayment.date`. `web/scripts/generate-asset-page.mjs` feeds those dates into instructions and text describing the “último pagamento” and number of payments. That turns an event date into an assertion about cash payment.

PETR4’s stored prose states that R$ 1.3481 was paid on 24 August 2026. In the audit’s saved `brapi.out` response, 24 August is the ex-date. The amount combines three entries: JCP of R$ 0.67407131 scheduled for 23 November, and JCP of R$ 0.20250435 plus a dividend of R$ 0.47156696 scheduled for 21 December. These are the saved audit provider records, not a newly retrieved direct B3 confirmation. They demonstrate why one event date cannot stand in for a payment date or count.

**Immediate containment:** remove unsupported payment assertions from existing content. Use “data ex” only where that date meaning has been established; otherwise omit the date pending verification. Updating a display label alone will leave false statements in persisted summaries, sections, FAQs, and potentially metadata.

**Durable fix:** introduce separate fields for data com, ex-date, payment date, amount, currency, dividend or JCP type, source, and source update time. Allow an unknown payment date. Preserve separate installments and event identities; do not infer payment dates from ex-dates. Distinguish scheduled payments from confirmed paid events.

Build the history table from these records. Label 12-month totals and yield with their actual date basis. An ex-date-based distribution yield can remain useful, but it should not be described as cash already paid. Update the methodology, existing JSON prose, rendered HTML, and Markdown alternates together.

### Generated crosslinks become unsupported product claims

The `web/src/app/recursos/[slug]/page.tsx` displays one catalog summary and then takes up to 24 generated ticker contexts for its “Nos ativos” list. Those contexts become the bulk of the feature explanation. Meanwhile, the generator and `web/scripts/validate-asset-page.mjs` require at least three distinct feature links inside ticker prose. This encourages forced connections.

The audit’s FGC example and the live Open Finance page show the consequence: bank shares are linked to deposit guarantees, and foreign brokerage imports are presented as Open Finance capabilities.

**Fix:** remove the generated “Nos ativos” prose from feature pages, remove mandatory feature-link quotas, and replace it with a small number of editorially selected links. Also repair the original ticker contexts, which can remain visible elsewhere. Product capabilities should come from a reviewed capability catalog and the shipped app.

The FGC covers specified eligible deposits and instruments, subject to coverage rules; owning a bank’s shares does not establish FGC protection. An FGC guide should distinguish eligible products, issuers, conglomerates, and the app’s actual supported subset. [FGC coverage and limits](https://www.fgc.org.br/sobre-garantia-fgc).

Open Finance Brasil participation is restricted to institutions authorized by Banco Central. This does not establish a general foreign brokerage connection capability. Pluggy’s possible additional connectors must be checked separately before making a product promise; foreign assets held through a Brazilian institution are also a different case. [Banco Central participation guidance](https://www.bcb.gov.br/meubc/faqs/s/open-finance).

### Units and asset descriptions

**ENEV3 capacity:** “7,2 GWh” is the wrong dimension for generating capacity. Eneva’s own announcement dated 28 October 2024 describes 7.2 GW in operation and construction. That supports a dated historical statement, not an automatic claim about capacity at the end of 2025 or today. Replace the statement with a dated issuer-backed fact, or remove it until one is available. Avoid a global GWh-to-GW replacement: GWh is valid for energy generated. [Eneva announcement](https://www.eneva.com.br/imprensa/noticias/eneva-adquire-ativos-do-btg-e-se-torna-a-maior-geradora-termica-do-pais/).

**Additional ENEV3 error:** its sections and FAQ say ordinary shares have priority over preferred shares in liquidation. Remove that generalization and verify any company-specific rights against the issuer’s current bylaws. Article 17 identifies capital reimbursement priority as a possible preference of preferred shares; the site’s blanket reversal is unsupported. [Article 17 in the CVM law reference](https://sistemas.cvm.gov.br/port/atos/leis/6404.asp).

**MXRF11 classification:** “FII de papel com foco em logística” needs replacement using a dated manager report. Distinguish the fund’s investment strategy from the sectors of properties securing underlying credit. The stored text also deserves a cross-section check for issuance dates highlighted in the audit. Do not replace one unsupported classification with another.

Across all three examples, attach an effective date and source to changeable business facts. A plausible sentence and a source URL are insufficient if the source does not support the exact claim.

## Changes that make the pages useful

### Replace feature filler with product guides

Use a common outline: what the feature does, how to use it, a real screenshot, a worked example, limitations, data handling, and a relevant next action. Keep examples factual and clearly illustrative. There is no need for an arbitrary 500-word minimum: Google explicitly says it has no preferred word count. Its guidance emphasizes original value, accuracy, and clear responsibility for content. [Google helpful content guidance](https://developers.google.com/search/docs/fundamentals/creating-helpful-content).

Prioritize Open Finance and FGC because they currently carry the highest trust risk, then the menu-bar widget and AI assistant because the app can demonstrate distinctive workflows.

| Feature page | Useful content to add |
| --- | --- |
| Carteira consolidada | Which asset types are supported, how positions are added, and how totals handle currencies and missing data. |
| Desempenho e preço médio | A worked purchase example; calculation assumptions and differences between price return, total return, and portfolio return. |
| Comparação com índices | Supported benchmarks, periods, currency treatment, and what makes a comparison meaningful. |
| Proventos | Payment history, dates and event types; distinguish announced events from money received. |
| Alertas de preço | Setup steps and actual triggering conditions, including whether the app must be running. |
| Widget da barra de menus | A screenshot of the menu bar, symbol selection, quote refresh behavior, and display limitations. |
| Assistente de IA | Demonstrated questions, available actions, local engines versus cloud providers, and which information is sent when cloud engines are selected. |
| Open Finance | Actual supported institutions and data types, consent, Pluggy’s role, renewal, sync limitations, disconnection, and deletion behavior. |
| Renda fixa | Supported instruments, issuer versus distributor, valuation assumptions, maturity, and coverage eligibility. |
| Monitor do FGC | An illustrative eligible CDB exposure across institutions in one conglomerate, exclusions, and actual app calculations. |
| Fundos de investimento | Sources, quota dates, valuation delays, and how the app identifies fund positions. |
| Comparador de fundos | A reproducible comparison with common dates and assumptions; explain missing history. |
| Controle de gastos | How transactions are imported, categorized, corrected, and stored; privacy and sync limitations. |

The existing screenshots cover overview, stocks, bonds, FGC, funds, expenses, insights, Open Finance, and AI. Verify each against the current release and use sanitized demonstration data. Capture fresh images for missing workflows.

### Improve the ticker template

Add a visible dividend or income table with type, amount and currency, data com, data ex, payment date, and source. Separate upcoming scheduled payments from historical paid events. Show unavailable fields explicitly instead of guessing. A “next payment” block should appear only when an announced date is supported.

Keep company descriptions and risk explanations concise. Remove repeated volatility figures and forced app promotions inside risk paragraphs. Prefer one useful product connection after the financial explanation.

For FIIs, prefer the terminology “rendimentos” where appropriate. A return illustration should show its assumptions and remain historical or illustrative; it must not imply guaranteed future income. Payment history is a higher priority than a “quanto rende R$ 10 mil” calculator.

Move frequently changing numbers into deterministic fact blocks. Avoid baking prices, yield, and latest-event dates repeatedly into generated prose. This makes refreshes safer and reduces contradictions.

### Make responsibility and privacy explicit

Add Sobre, Privacidade, Termos, and Contato pages linked from the footer and relevant download or Open Finance journeys. Identify the actual operator, explain the product’s scope, and provide a working support channel. Represent the real operator accurately; a personal project does not need an invented company identity or CNPJ.

The privacy explanation needs a verified data-flow inventory. The repository describes Pluggy integration and local and cloud AI options, including OpenAI, Anthropic, DeepSeek, and Gemini. A blanket “nothing leaves your device” promise would therefore be misleading. Explain which data stays local, which reaches Pluggy or another service, when cloud AI receives information, how credentials are stored, and what disconnecting or deleting actually removes.

Publish an editorial policy describing sources, calculations, correction requests, automation, and review. Show author or reviewer identities and review dates only when those people actually performed the work. A disclaimer cannot substitute for accurate financial statements.

The build scripts still package `StockBar.app` and `StockBar-*.dmg`; the release workflow uses that name. A Cymba-branded, notarized direct-download release would improve the trust experience, but it is a separate release-engineering task. Preserve updater compatibility and signing identity deliberately during a rename.

## A realistic delivery sequence

Estimates below are working effort for an engineer and, where specified, an editor. They are planning ranges rather than elapsed delivery guarantees. Reliable event data access and owner input can extend them. The rows overlap and should not be added as a fixed quote.

| Order | Deliverable | Indicative effort | Dependency |
| --- | --- | --- | --- |
| 1 | Contain known false claims; remove generated feature filler; patch flagged stored content and metadata | Half to one engineering day plus review | No external credentials required |
| 2 | Correct date contract and generator; add targeted regression fixtures; migrate affected existing content | One to three engineering days | Verified meaning of existing source fields |
| 3 | Add reliable per-installment event ingestion and payment tables | Two to five engineering days plus sample reconciliation | Provider access, coverage, and redistribution terms |
| 4 | Rewrite Open Finance and FGC guides, then widget and AI; add screenshots | Two to four combined engineering and editorial days | Verified shipped behavior and sanitized images |
| 5 | Publish operator, contact, privacy, terms, and editorial pages | One to two implementation days plus owner and legal review time | Actual operator, data flows, contact details, and policy decisions |
| 6 | Add quote and event refresh, freshness checks, and alerts | One to three engineering days | Data access and deployment credentials |
| 7 | Review 50 priority tickers and record corrections | Roughly 17–33 editorial hours at 20–40 minutes each, plus difficult cases | Source access and someone competent to review the content |
| 8 | Rewrite the remaining nine feature guides and the hub | Two to four combined days | Same product verification process |

For the first release, aim for contained factual errors, corrected date semantics, two substantial feature guides, and accurate operator and privacy information. Full event ingestion and human review can continue behind that work; do not advertise the entire catalog as reviewed until it is.

Choose the first 50 tickers using Search Console traffic once available. Until then, include the flagged tickers and prioritize high-visibility pages, complex dividend or JCP events, financial institutions, unusual fund classifications, and leveraged or otherwise complex ETFs. The other pages still need automated checks and risk-based sampling.

Restore measurement alongside these changes. It should not delay removing known false statements.

## Keep facts fresh without regenerating the site narrative

The website currently reads stored content. Its CI workflow validates pages on changes but has no scheduled data refresh. Edge caching does not make old JSON fresh.

Start with a daily market-data refresh after the relevant market closes, a source-aware event refresh, and a periodic check for new issuer or manager reports. Separate numerical updates from editorial review and LLM generation. Refreshing prices should not require rewriting 387 company descriptions.

For an initial service target, flag data older than two relevant trading sessions and show a stale-data message when the target is missed. Preserve market calendars, quote delays, currency, and the actual as-of time. Keep source observation time, fetch time, publication time, and human review date separate.

Validate the new dataset before publication, publish it with a corresponding site deployment or supported revalidation, and retain the last valid dataset when ingestion fails. A last valid snapshot should remain visibly dated.

Only then tune Vercel and Cloudflare caching using the deployed Next.js behavior. A blanket HTML cache rule can mishandle framework response variants; cache configuration needs variant and invalidation checks. Weekly refresh is a reasonable minimum for some editorial facts, but weak for pages presenting current prices.

## Acceptance checks before expanding the catalog

1. **Dividend semantics:** PETR4’s audited example never appears as paid on 24 August. Separate installments remain separate. Missing payment dates remain unknown. Historical totals state whether they use ex-date or payment date.

2. **Stored content migration:** check summaries, sections, FAQs, feature contexts, metadata, structured data, HTML, and Markdown alternates for the old false statements.

3. **Regulatory and capability claims:** no page implies shares are FGC-covered or promises unverified foreign brokerage connections. Product and eligibility claims are reviewed against a controlled catalog and authoritative references.

4. **Units and classifications:** capacity and generated energy use their proper dimensions; fund strategy and company-specific rights have dated supporting evidence.

5. **Source support:** a source reference must support the claim attached to it. Existing validation checks source indices and structural rules; it does not establish factual entailment.

6. **Cross-section consistency:** the same issuer, fund strategy, issuance date, benchmark, price snapshot, and dividend event must agree across the page and its metadata.

7. **Freshness and failure behavior:** a failed refresh does not publish partial data or mark old data as newly reviewed. The visible as-of date matches the underlying records.

8. **Human review:** the first 50 reviewed tickers have a reviewer, date, evidence, and correction log. Reopen review when material source facts change.

9. **Feature usefulness:** each rewritten feature page demonstrates an actual task, includes a representative screenshot, and explains material limitations without generated ticker padding.

10. **Readability:** repair incomplete descriptions such as HSAF11’s text ending “beta de 0,21 contra o” and TRXB11’s ending “volatilidade de 41,63% em”. Shorten long sentences and avoid duplicate numerical explanations.

Implement targeted regression tests for date semantics, installments, and meaningful failure cases. A keyword blacklist alone cannot establish whether a financial sentence is correct. Retain human review for facts that need interpretation.

Pause new ticker generation until this gate is functioning. The plugin’s 50-page threshold is its own workflow rule; it is not a Google rule against having more than 50 templated pages.

## Audit items to narrow or defer

| Audit item | Current assessment | Practical action |
| --- | --- | --- |
| Unknown ticker URLs return 200 | Rechecks of `/acoes/xxxx99`, `/acoes/mxrf11`, and `/acoes/PETR4` returned HTTP 404. The route already calls `notFound()`. | Do not implement a duplicate missing-page handler. Add case and wrong-category redirects only for a ticker known to exist. |
| Missing WebPage publisher and Dataset description | Both are already present in `web/src/lib/json-ld.ts`. | Focus schema work on truthful operator details, real screenshots, actual release information, and pricing once decided. |
| Cloudflare must report HIT | Cache status alone says little about financial accuracy or usefulness. | Fix source refresh and deployment first, then measure safe cache behavior. |
| All feature pages need 500 words | This is not a Google requirement. | Answer the task completely with evidence and screenshots; avoid word-count padding. |
| Common Crawl has no record | This cannot establish that the site has zero backlinks. | Use Search Console and other available link evidence when access is restored. |
| New comparison and pricing pages | Potentially useful, after core trust and product facts are settled. | Publish actual pricing and dated, verifiable comparisons. Do not invent competitor limitations or a free price. |
| Mobile email handoff | Useful, but email collection introduces another service and privacy flow. | A copy or share link is a smaller first step; add email only with a defined delivery and retention process. |
| App Store, Setapp, and launch channels | External eligibility, review, distribution, and marketing work | Treat as a later track. Direct-download notarization and App Store distribution have different requirements. |
| Knowledge panel or sitelinks by a deadline | Search engines control these outcomes. | Measure indexing, qualified impressions, useful visits, and download handoffs instead. |
| Chromium audit runtime mismatch | A tooling setup issue | Repair the audit environment separately; it does not fix published content. |

The highest-value next work is accuracy repair, useful feature explanations, clear operator and data-handling information, and a repeatable freshness and review process. More schema and more acquisition pages become worthwhile after those are reliable.

## Decisions and evidence needed from the owner

Implementation can begin on containment and validation without additional owner decisions. Publication of the trust and commercial pages needs the actual operating identity and support address, current pricing or release status, and confirmed data retention and deletion behavior. Direct-download notarization requires the appropriate Apple signing setup. Data ingestion needs confirmation of source access and publication rights.

The review used the supplied `FULL-AUDIT-REPORT.md` and `content/verify/brapi.out` under:

`/private/tmp/claude-501/-Users-gabrielreis-Documents/4e4fbd1c-bd81-4d5f-9798-bd08c00a3b76/scratchpad/audit-cymba/`

Those are temporary evidence paths. Preserve the relevant source snapshots and correction records with the eventual implementation.

Primary repository starting points: `web/scripts/asset-stats.mjs`, `web/scripts/generate-asset-page.mjs`, `web/scripts/validate-asset-page.mjs`, `web/src/data/schema/asset-page.ts`, `web/src/data/app-features.json`, `web/src/app/recursos/[slug]/page.tsx`, `web/src/app/metodologia/page.tsx`, `web/src/components/asset-page.tsx`, `web/src/lib/json-ld.ts`, `.github/workflows/web.yml`, and `macOS/build.sh`.

