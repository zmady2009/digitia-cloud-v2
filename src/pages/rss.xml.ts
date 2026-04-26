import rss from '@astrojs/rss';

const postModules = import.meta.glob('/src/content/pages/fr/blog/*.mdx', { eager: true }) as Record<string, any>;

const posts = Object.values(postModules)
  .filter(p => p.frontmatter)
  .sort((a, b) => new Date(b.frontmatter.date).getTime() - new Date(a.frontmatter.date).getTime());

export const GET = () => rss({
  title: 'Digitia Solutions — Blog',
  description: 'Articles sur l\'IA, l\'automatisation et la transformation digitale en Afrique.',
  site: 'https://digitia.cloud',
  items: posts.map((post) => {
    const slug = Object.keys(postModules).find(k => postModules[k] === post)?.split('/').pop()?.replace('.mdx', '');
    return {
      title: post.frontmatter.title,
      description: post.frontmatter.description,
      pubDate: new Date(post.frontmatter.date),
      link: `/fr/blog/${slug}`,
      author: post.frontmatter.author || 'Madi ZONGO',
    };
  }),
});
