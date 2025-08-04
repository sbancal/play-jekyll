---
layout: default
---

<div class="home">
  <h1>Hello World!</h1>
  <p>Welcome to my Jekyll site. This is a simple Hello World example.</p>

  <h2>About Jekyll</h2>
  <p>Jekyll is a static site generator that's perfect for GitHub Pages. It transforms your plain text into static websites and blogs.</p>

  <h2>Getting Started</h2>
  <p>You can edit this page by modifying the <code>index.md</code> file in the root directory.</p>

  <h2>Posts</h2>
  {% if site.posts.size > 0 %}
    <ul>
      {% for post in site.posts %}
        <li>
          <a href="{{ post.url | relative_url }}">{{ post.title }}</a>
          <span class="post-date">{{ post.date | date: "%B %d, %Y" }}</span>
        </li>
      {% endfor %}
    </ul>
  {% else %}
    <p>No posts yet. Create your first post in the <code>_posts</code> directory!</p>
  {% endif %}
</div>
