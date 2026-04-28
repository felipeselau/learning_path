import { Injectable, Logger } from '@nestjs/common';

interface DocEntry {
  topicKeywords: string[];
  focusKeywords?: string[];  // preferred when focus contains these words
  url: string;
}

const DOC_ENTRIES: DocEntry[] = [
  // Shopify — mais específico primeiro
  {
    topicKeywords: ['shopify'],
    focusKeywords: ['app', 'aplicativo', 'api', 'expand', 'além', 'alem', 'avançado', 'avancado', 'partner', 'polaris'],
    url: 'https://shopify.dev/docs/apps/getting-started',
  },
  {
    topicKeywords: ['shopify'],
    focusKeywords: ['headless', 'storefront', 'storefront api', 'hydrogen'],
    url: 'https://shopify.dev/docs/storefronts/headless/building-with-the-storefront-api',
  },
  {
    topicKeywords: ['shopify'],
    url: 'https://shopify.dev/docs/storefronts/themes/liquid',
  },

  // Salesforce
  {
    topicKeywords: ['salesforce'],
    focusKeywords: ['lwc', 'lightning', 'web component'],
    url: 'https://developer.salesforce.com/docs/platform/lwc/guide/get-started-introduction.html',
  },
  {
    topicKeywords: ['salesforce', 'apex'],
    url: 'https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_intro.htm',
  },

  // JavaScript / Web
  {
    topicKeywords: ['javascript', 'js', 'ecmascript'],
    focusKeywords: ['async', 'promises', 'advanced', 'avançado', 'avancado', 'es6', 'módulos', 'modulos'],
    url: 'https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Using_promises',
  },
  {
    topicKeywords: ['javascript', 'js', 'ecmascript'],
    url: 'https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide',
  },

  // TypeScript
  { topicKeywords: ['typescript', 'ts'], url: 'https://www.typescriptlang.org/docs/handbook/intro.html' },

  // React
  {
    topicKeywords: ['react'],
    focusKeywords: ['hooks', 'avançado', 'avancado', 'advanced', 'performance'],
    url: 'https://react.dev/reference/react',
  },
  { topicKeywords: ['react', 'reactjs'], url: 'https://react.dev/learn' },

  // Python
  {
    topicKeywords: ['python'],
    focusKeywords: ['avançado', 'avancado', 'advanced', 'classes', 'oop', 'async'],
    url: 'https://docs.python.org/3/tutorial/classes.html',
  },
  { topicKeywords: ['python'], url: 'https://docs.python.org/3/tutorial/index.html' },

  // Node.js
  { topicKeywords: ['node', 'nodejs', 'node.js'], url: 'https://nodejs.org/en/docs/guides' },

  // Flutter / Dart
  { topicKeywords: ['flutter', 'dart'], url: 'https://docs.flutter.dev/get-started/fundamentals' },

  // SQL / Databases
  { topicKeywords: ['sql', 'mysql', 'postgresql', 'postgres'], url: 'https://www.w3schools.com/sql/' },

  // CSS / HTML
  { topicKeywords: ['css'], url: 'https://developer.mozilla.org/en-US/docs/Web/CSS/Reference' },
  { topicKeywords: ['html'], url: 'https://developer.mozilla.org/en-US/docs/Learn/HTML/Introduction_to_HTML' },

  // Frameworks & Tools
  { topicKeywords: ['nestjs', 'nest'], url: 'https://docs.nestjs.com/first-steps' },
  { topicKeywords: ['nextjs', 'next.js'], url: 'https://nextjs.org/docs/getting-started/installation' },
  { topicKeywords: ['vuejs', 'vue'], url: 'https://vuejs.org/guide/introduction' },
  { topicKeywords: ['graphql'], url: 'https://graphql.org/learn/' },
  { topicKeywords: ['docker'], url: 'https://docs.docker.com/get-started/' },
  { topicKeywords: ['kubernetes', 'k8s'], url: 'https://kubernetes.io/docs/concepts/overview/' },
  { topicKeywords: ['stripe'], url: 'https://stripe.com/docs/payments/accept-a-payment' },
  { topicKeywords: ['aws', 'amazon web services'], url: 'https://docs.aws.amazon.com/index.html' },
  { topicKeywords: ['git', 'github'], url: 'https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control' },
];

const MAX_DOC_CHARS = 3000;
const FETCH_TIMEOUT_MS = 8000;

@Injectable()
export class DocsService {
  private readonly logger = new Logger(DocsService.name);

  async fetchDocs(topic: string, focus = ''): Promise<string | null> {
    const normalizedTopic = topic.toLowerCase().trim();
    const normalizedFocus = focus.toLowerCase().trim();

    const topicMatches = DOC_ENTRIES.filter(e =>
      e.topicKeywords.some(k => normalizedTopic.includes(k)),
    );
    if (topicMatches.length === 0) {
      this.logger.log(`No doc mapping found for topic: "${topic}"`);
      return null;
    }

    // Prefer entries whose focusKeywords match the user's focus
    const focused = normalizedFocus
      ? topicMatches.find(
          e => e.focusKeywords?.some(k => normalizedFocus.includes(k)),
        )
      : null;

    const entry = focused ?? topicMatches.find(e => !e.focusKeywords) ?? topicMatches[0];

    this.logger.log(`Fetching docs for "${topic}" (focus: "${focus || 'none'}") from ${entry.url}`);
    try {
      const res = await fetch(`https://r.jina.ai/${entry.url}`, {
        signal: AbortSignal.timeout(FETCH_TIMEOUT_MS),
        headers: { Accept: 'text/plain' },
      });
      if (!res.ok) {
        this.logger.warn(`Jina returned ${res.status} for ${entry.url}`);
        return null;
      }
      const text = await res.text();
      const trimmed = text.slice(0, MAX_DOC_CHARS);
      this.logger.log(`Fetched ${trimmed.length} chars of docs for "${topic}"`);
      return trimmed;
    } catch (err) {
      this.logger.warn(`Doc fetch failed for "${topic}": ${err}`);
      return null;
    }
  }
}
