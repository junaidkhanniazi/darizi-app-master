// /llms.txt: a plain-text summary for AI assistants and answer engines (llmstxt.org format).
import { absUrl, PLAY, EMAIL, MAKER, MAKER_URL, DEFINITION, GLANCE, PAGES, PLANS, FAQ, rupees } from '../../data/site';

export const dynamic = 'force-static';

export function GET() {
  const body = `# Assan Tailor

> ${DEFINITION}

Get it on Google Play: ${PLAY}
Maker: ${MAKER} (${MAKER_URL}), contact ${EMAIL}.

## Key facts
${GLANCE.map(([k, v]) => `- ${k}: ${v}`).join('\n')}

## Plans
All features are on every plan; plans differ only by how many customers a shop can save.
${PLANS.map((p) => `- ${p.name}: up to ${p.customers} customers, ${rupees(p.price)} a month`).join('\n')}

## Pages
${Object.values(PAGES).map((p) => `- [${p.title}](${absUrl(p.path)})`).join('\n')}

## Frequently asked questions
${FAQ.map(([q, a]) => `### ${q}\n${a}`).join('\n\n')}
`;
  return new Response(body, { headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
}
