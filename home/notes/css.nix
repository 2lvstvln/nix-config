{ theme }:
let
  a = theme.ash;
in
{
  theme = ''
    .theme-dark {
      --background-primary: ${a.base};
      --background-primary-alt: ${a.mantle};
      --background-secondary: ${a.mantle};
      --background-secondary-alt: ${a.crust};
      --background-modifier-border: ${a.surface1};
      --background-modifier-border-hover: ${a.surface2};
      --background-modifier-border-focus: ${a.mauve};
      --background-modifier-hover: ${a.surface0};
      --background-modifier-active-hover: ${a.surface1};

      --text-normal: ${a.text};
      --text-muted: ${a.subtext0};
      --text-faint: ${a.overlay0};
      --text-accent: ${a.mauve};
      --text-accent-hover: ${a.pink};
      --text-on-accent: ${a.base};
      --text-selection: ${a.mauve}44;
      --text-highlight-bg: ${a.yellow}38;

      --interactive-normal: ${a.surface0};
      --interactive-hover: ${a.surface1};
      --interactive-accent: ${a.mauve};
      --interactive-accent-hover: ${a.pink};

      --link-color: ${a.mauve};
      --link-unresolved-color: ${a.overlay1};
      --tag-color: ${a.teal};
      --tag-background: ${a.teal}1f;
      --code-background: ${a.surface0};
      --code-normal: ${a.lavender};
      --blockquote-border-color: ${a.mauve};
      --hr-color: ${a.surface1};
      --icon-color: ${a.overlay2};
      --icon-color-hover: ${a.text};
      --icon-color-active: ${a.mauve};
      --scrollbar-thumb-bg: ${a.surface1};
      --scrollbar-active-thumb-bg: ${a.surface2};

      --h1-color: ${a.pink};
      --h2-color: ${a.mauve};
      --h3-color: ${a.lavender};
      --h4-color: ${a.teal};
      --h5-color: ${a.green};
      --h6-color: ${a.overlay2};

      --radius-s: 6px;
      --radius-m: 10px;
      --radius-l: 14px;
      --radius-xl: 18px;
    }
    .theme-dark .workspace-tabs .workspace-tab-header.is-active,
    .theme-dark .view-header { background: transparent; }
    .theme-dark .workspace-split.mod-root .workspace-tab-header-container { background: ${a.mantle}; }
    .theme-dark .status-bar { background: transparent; border: none; color: ${a.overlay0}; }
    .theme-dark .nav-file-title.is-active,
    .theme-dark .tree-item-self.is-active {
      background: ${a.mauve}1f;
      color: ${a.pink};
      border-radius: var(--radius-s);
    }
    .theme-dark .markdown-rendered h1,
    .theme-dark .cm-s-obsidian .HyperMD-header-1 {
      letter-spacing: 0.01em;
      padding-bottom: 0.2em;
      border-bottom: 1px solid ${a.surface1};
    }
    .theme-dark .inline-title { color: ${a.pink}; font-weight: 700; }
    .theme-dark .markdown-rendered pre,
    .theme-dark .cm-s-obsidian .HyperMD-codeblock-bg { border-radius: var(--radius-m); }
    .theme-dark .callout {
      border: 1px solid ${a.surface1};
      border-radius: var(--radius-m);
      background: ${a.surface0}99;
    }
    .theme-dark .markdown-rendered blockquote {
      border-left: 3px solid ${a.mauve};
      background: ${a.surface0}66;
      border-radius: 0 var(--radius-s) var(--radius-s) 0;
    }
    .theme-dark .markdown-rendered img { border-radius: var(--radius-m); }
    .theme-dark .markdown-rendered hr {
      border: none;
      height: 1px;
      background: linear-gradient(90deg, transparent, ${a.mauve}88, transparent);
    }
    ::-webkit-scrollbar { width: 8px; height: 8px; }
    ::-webkit-scrollbar-thumb { border-radius: 8px; border: 2px solid transparent; background-clip: padding-box; }
  '';

  writing = ''
    .theme-dark {
      --font-text-theme: "Literata", "Noto Serif", serif;
      --font-interface-theme: "Inter";
      --font-monospace-theme: "JetBrainsMono Nerd Font";
      --line-height-normal: 1.85;
      --file-line-width: 41rem;
      --p-spacing: 1.25rem;

      --h1-font: var(--font-interface);
      --h2-font: var(--font-interface);
      --h3-font: var(--font-interface);
      --h4-font: var(--font-interface);
      --h5-font: var(--font-interface);
      --h6-font: var(--font-interface);
      --h1-size: 1.9em;
      --h2-size: 1.5em;
      --h3-size: 1.25em;
      --h4-size: 1.1em;
      --h1-weight: 700;
      --h2-weight: 650;
      --h3-weight: 600;
      --h4-weight: 600;
      --inline-title-font: var(--font-interface);
      --inline-title-size: 2.1em;
      --inline-title-weight: 700;

      --bold-color: ${a.pink};
      --bold-weight: 650;
      --italic-color: ${a.lavender};
      --code-size: 0.86em;
      --list-indent: 1.7em;
      --list-spacing: 0.2em;
      --checkbox-color: ${a.mauve};
      --checkbox-color-hover: ${a.pink};
      --caret-color: ${a.pink};
    }

    .theme-dark .cm-cursor,
    .theme-dark .cm-dropCursor { border-left: 2px solid ${a.pink}; }

    .theme-dark .markdown-source-view.mod-cm6 .cm-content { padding-top: 2.5rem; }

    .theme-dark .markdown-rendered a.internal-link {
      text-decoration: none;
      border-bottom: 1px solid ${a.mauve}55;
      transition: border-color 0.15s ease;
    }
    .theme-dark .markdown-rendered a.internal-link:hover { border-bottom-color: ${a.pink}; }
    .theme-dark .cm-s-obsidian span.cm-hmd-internal-link { text-decoration: none; }

    .theme-dark .workspace-ribbon,
    .theme-dark .status-bar {
      opacity: 0.4;
      transition: opacity 0.25s ease;
    }
    .theme-dark .workspace-ribbon:hover,
    .theme-dark .status-bar:hover { opacity: 1; }

    .theme-dark .workspace-leaf-content[data-type="markdown"] .view-actions {
      opacity: 0;
      transition: opacity 0.2s ease;
    }
    .theme-dark .workspace-leaf-content[data-type="markdown"] .view-header:hover .view-actions { opacity: 1; }
  '';

  graph = ''
    .theme-dark .graph-view.color-fill { color: ${a.pink}; }
    .theme-dark .graph-view.color-fill-focused { color: ${a.mauve}; }
    .theme-dark .graph-view.color-fill-highlight { color: ${a.lavender}; }
    .theme-dark .graph-view.color-fill-unresolved { color: ${a.overlay0}; }
    .theme-dark .graph-view.color-fill-tag { color: ${a.teal}; }
    .theme-dark .graph-view.color-fill-attachment { color: ${a.yellow}; }
    .theme-dark .graph-view.color-circle { color: ${a.mauve}; }
    .theme-dark .graph-view.color-line { color: ${a.overlay1}66; }
    .theme-dark .graph-view.color-arrow { color: ${a.overlay2}; }
    .theme-dark .graph-view.color-text { color: ${a.subtext0}; }
    .workspace-leaf-content[data-type="graph"] .view-content,
    .workspace-leaf-content[data-type="localgraph"] .view-content {
      background:
        radial-gradient(ellipse at 50% 45%, ${a.surface0} 0%, ${a.base} 55%, ${a.crust} 100%);
    }
    .workspace-leaf-content[data-type="graph"] canvas,
    .workspace-leaf-content[data-type="localgraph"] canvas {
      filter: drop-shadow(0 0 3px ${a.mauve}aa) saturate(1.15);
    }
  '';

  pulse = ''
    @keyframes synapse {
      0%, 100% { filter: drop-shadow(0 0 2px ${a.mauve}88) brightness(1); }
      50% { filter: drop-shadow(0 0 7px ${a.mauve}cc) brightness(1.18); }
    }
    .workspace-leaf-content[data-type="graph"] canvas,
    .workspace-leaf-content[data-type="localgraph"] canvas {
      animation: synapse 5s ease-in-out infinite;
    }
  '';
}
