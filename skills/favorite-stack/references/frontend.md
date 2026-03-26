# Frontend Reference: Alpine.js + Pico.css

## Alpine.js

Alpine.js provides reactive state directly in HTML. Keep JS minimal — if logic gets complex, extract it to a component function.

### Basic State

```html
<div x-data="{ count: 0 }">
  <button @click="count++">+</button>
  <span x-text="count"></span>
</div>
```

### Async Initialization

```html
<div x-data="{ items: [], loading: true }"
     x-init="items = await fetch('/api/items').then(r => r.json()); loading = false">
  <div x-show="loading">Loading…</div>
  <template x-for="item in items" :key="item.id">
    <li x-text="item.name"></li>
  </template>
</div>
```

### Component Functions (for reusable / complex state)

Extract to a `<script>` block or a `.ts` module when state has multiple methods.

```html
<div x-data="todoList()">
  <input x-model="newItem" @keyup.enter="add()" placeholder="Add item" />
  <template x-for="item in items" :key="item.id">
    <li x-text="item.text" @click="remove(item.id)"></li>
  </template>
</div>

<script>
function todoList() {
  return {
    items: [],
    newItem: '',
    add() {
      if (!this.newItem.trim()) return;
      this.items.push({ id: Date.now(), text: this.newItem });
      this.newItem = '';
    },
    remove(id) {
      this.items = this.items.filter(i => i.id !== id);
    },
  };
}
</script>
```

### Useful Directives

| Directive | Purpose |
|---|---|
| `x-data` | Declare reactive state |
| `x-init` | Run code on mount (supports `await`) |
| `x-show` | Toggle visibility (keeps DOM) |
| `x-if` | Conditional render (removes from DOM) |
| `x-for` | Loop — always add `:key` |
| `x-text` | Set text content |
| `x-html` | Set innerHTML (careful with user input) |
| `x-model` | Two-way binding for inputs |
| `x-bind` / `:` | Bind attribute dynamically |
| `x-on` / `@` | Event listener |
| `x-ref` | Grab a DOM reference |

---

## Pico.css

Pico.css styles semantic HTML elements automatically. Write good HTML — Pico does the rest.

### Core Principle: Semantic Elements First

Pico styles `<article>`, `<header>`, `<footer>`, `<nav>`, `<main>`, `<section>`, `<aside>`, `<dialog>` directly. Use these before reaching for `<div>`.

### Card Pattern

```html
<article>
  <header>Card Title</header>
  <p>Card body content goes here.</p>
  <footer>
    <a href="/details" role="button">View details</a>
    <a href="#" role="button" class="secondary">Cancel</a>
  </footer>
</article>
```

### Form Pattern

Pico styles `<label>`, `<input>`, `<select>`, `<textarea>` inside `<fieldset>` automatically.

```html
<form>
  <fieldset>
    <label>
      Name
      <input type="text" name="name" placeholder="Your name" required />
    </label>
    <label>
      Email
      <input type="email" name="email" placeholder="you@example.com" />
    </label>
  </fieldset>
  <button type="submit">Submit</button>
</form>
```

### Navigation

```html
<nav>
  <ul>
    <li><strong>App Name</strong></li>
  </ul>
  <ul>
    <li><a href="/dashboard">Dashboard</a></li>
    <li><a href="/settings">Settings</a></li>
    <li><a href="/logout" role="button" class="secondary">Log out</a></li>
  </ul>
</nav>
```

### Buttons

```html
<button>Primary</button>
<button class="secondary">Secondary</button>
<button class="contrast">Contrast</button>
<a href="#" role="button">Link as button</a>
<button disabled>Disabled</button>
```

### Light / Dark Theme

Set on `<html>`:

```html
<html data-theme="light">  <!-- or "dark" -->
```

Toggle with Alpine:
```html
<html :data-theme="dark ? 'dark' : 'light'" x-data="{ dark: false }">
  <button @click="dark = !dark">Toggle theme</button>
```

### Custom Properties

Override Pico's defaults with CSS custom properties:

```css
:root {
  --pico-font-size: 16px;
  --pico-border-radius: 0.5rem;
  --pico-primary: #6366f1;        /* indigo */
  --pico-primary-hover: #4f46e5;
}
```
