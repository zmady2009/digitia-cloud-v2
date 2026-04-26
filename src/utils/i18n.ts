// i18n utilities — Digitia v2

export type Lang = 'fr' | 'en';

export const defaultLang: Lang = 'fr';
export const supportedLangs: Lang[] = ['fr', 'en'];

/** Translation dictionary — add keys as needed */
export const t = {
  fr: {
    'site.name': 'Digitia Solutions',
    'site.tagline': 'IA & Automatisation',
    'nav.services': 'Services',
    'nav.training': 'Formation',
    'nav.about': 'À propos',
    'nav.blog': 'Blog',
    'nav.contact': 'Contact',
    'cta.services': 'Découvrir nos services',
    'cta.training': 'Explorer les formations',
    'cta.contact': 'Nous contacter',
    'hero.title': "L'IA au service de votre performance",
    'hero.subtitle': 'Conseil QHSE-IA, automatisation avec n8n, et formations — Digitia vous accompagne dans votre transformation digitale.',
    'footer.rights': 'Tous droits réservés.',
    'lang.switch': 'English',
  },
  en: {
    'site.name': 'Digitia Solutions',
    'site.tagline': 'AI & Automation',
    'nav.services': 'Services',
    'nav.training': 'Training',
    'nav.about': 'About',
    'nav.blog': 'Blog',
    'nav.contact': 'Contact',
    'cta.services': 'Discover our services',
    'cta.training': 'Explore courses',
    'cta.contact': 'Contact us',
    'hero.title': 'AI for your performance',
    'hero.subtitle': 'QHSE-AI consulting, n8n automation, and training — Digitia supports your digital transformation.',
    'footer.rights': 'All rights reserved.',
    'lang.switch': 'Français',
  },
};

export function translate(key: string, lang: Lang): string {
  return t[lang]?.[key as keyof typeof t.fr] || t[defaultLang]?.[key as keyof typeof t.fr] || key;
}

/** Get page metadata by language */
export function getMeta(lang: Lang, page?: string) {
  const titles: Record<string, Record<string, string>> = {
    index: { fr: 'Digitia Solutions — IA & Automatisation', en: 'Digitia Solutions — AI & Automation' },
    'services/qhse-ia': { fr: 'Conseil QHSE-IA', en: 'QHSE-AI Consulting' },
    'services/automatisation': { fr: 'Automatisation n8n', en: 'n8n Automation' },
    'formation/cursus-ia': { fr: 'Cursus IA Complet', en: 'Complete AI Curriculum' },
    'formation/entreprises': { fr: 'Formation Entreprises', en: 'Corporate Training' },
    'a-propos': { fr: 'À propos', en: 'About' },
    blog: { fr: 'Blog', en: 'Blog' },
    contact: { fr: 'Contact', en: 'Contact' },
  };

  const defaults: Record<string, string> = {
    fr: "Digitia Solutions — Conseil IA & Automatisation en Afrique",
    en: "Digitia Solutions — AI Consulting & Automation in Africa",
  };

  const title = titles[page || '']?.[lang] || defaults[lang];
  const descriptions: Record<string, string> = {
    fr: 'Services IA, automatisation n8n et formations pour les professionnels et entreprises en Afrique francophone.',
    en: 'AI services, n8n automation and training for professionals and businesses in francophone Africa.',
  };

  return {
    title,
    description: descriptions[lang] || descriptions['fr'],
  };
}
