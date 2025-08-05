---
layout: default
---

# Hello World!
{:.home}

Welcome to my Jekyll site. This is a simple Hello World example.

## About Jekyll

Jekyll is a static site generator that's perfect for GitHub Pages. It transforms your plain text into static websites and blogs.

## Getting Started

You can edit this page by modifying the `index.md` file in the root directory.

## Posts

{% if site.posts.size > 0 %}

{% for post in site.posts %}
- [{{ post.title }}]({{ post.url | relative_url }}) - _{{ post.date | date: "%B %d, %Y" }}_{:.post-date}
{% endfor %}

{% else %}
No posts yet. Create your first post in the `_posts` directory!
{% endif %}
