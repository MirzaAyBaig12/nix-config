# Zen Browser userChrome.css: Catppuccin Mocha + Mauve, plus overrides for Zia / Nova UI.
# A home-manager module, imported by ./zen.nix. Kept apart so the browser config
# (zen.nix) isn't buried under a few hundred lines of CSS.
{ ... }:
{
  # Catppuccin Mocha / Mauve browser chrome. The space background variables must be
  # overridden on Zen's background elements themselves; setting them only on :root
  # loses to the inline values Zen writes for each space.
  programs.zen-browser.profiles.default.userChrome = ''
    /* Catppuccin Mocha palette and Zen design tokens, following Zenppuccin's
       userChrome approach (MIT: github.com/avodahrwx/zenppuccin). */
    :root {
      color-scheme: dark !important;
      --ctp-crust: #11111b;
      --ctp-base: #1e1e2e;
      --ctp-mantle: #181825;
      --ctp-surface0: #313244;
      --ctp-surface1: #45475a;
      --ctp-text: #cdd6f4;
      --ctp-subtext0: #a6adc8;
      --ctp-mauve: #cba6f7;
      --ctp-mauve-text: #d7b6ff;

      --zen-branding-dark: var(--ctp-crust) !important;
      --zen-branding-paper: var(--ctp-base) !important;
      --zen-branding-bg: var(--ctp-base) !important;
      --zen-branding-bg-reverse: var(--ctp-text) !important;
      --zen-primary-color: #cba6f7 !important;
      --zen-colors-primary: var(--ctp-surface0) !important;
      --zen-colors-secondary: var(--ctp-surface1) !important;
      --zen-colors-tertiary: var(--ctp-mantle) !important;
      --zen-colors-hover-bg: var(--ctp-surface1) !important;
      --zen-colors-primary-foreground: var(--ctp-text) !important;
      --zen-colors-border: var(--ctp-surface0) !important;
      --zen-dialog-background: var(--ctp-base) !important;
      --zen-in-content-dialog-background: var(--ctp-base) !important;
      --zen-urlbar-background: var(--ctp-surface0) !important;
      --zen-secondary-btn-color: var(--ctp-text) !important;

      --zen-main-browser-background: var(--ctp-mantle) !important;
      --zen-main-browser-background-old: var(--ctp-mantle) !important;
      --zen-main-browser-background-toolbar: var(--ctp-mantle) !important;
      --zen-main-browser-background-toolbar-old: var(--ctp-mantle) !important;
      --zen-background-opacity: 1 !important;
      --zen-themed-toolbar-bg: var(--ctp-mantle) !important;
      --zen-themed-toolbar-bg-transparent: var(--ctp-mantle) !important;
      --zen-appcontent-border: 1px solid var(--sidebar-background-color) !important;

      --toolbox-textcolor: var(--ctp-text) !important;
      --toolbox-textcolor-inactive: var(--ctp-subtext0) !important;
      --toolbar-color: var(--ctp-text) !important;
      --lwt-text-color: var(--ctp-text) !important;
      --sidebar-text-color: var(--ctp-text) !important;
      --toolbar-color-scheme: dark !important;
      --toolbar-bgcolor: var(--ctp-base) !important;
      --sidebar-background-color: var(--ctp-mantle) !important;
      --arrowpanel-background: var(--ctp-base) !important;
      --arrowpanel-color: var(--ctp-text) !important;
      --arrowpanel-border-color: var(--ctp-surface0) !important;
      --panel-background-color: var(--ctp-base) !important;
      --panel-text-color: var(--ctp-text) !important;
      --panel-border-color: var(--ctp-surface0) !important;
      --panel-separator-color: var(--ctp-surface0) !important;
      --popup-background-color: var(--ctp-base) !important;
      --popup-border-color: var(--ctp-surface0) !important;
    }

    /* Zen writes the per-space gradient inline on these elements. Override there. */
    #zen-browser-background,
    #zen-toolbar-background {
      --zen-main-browser-background: var(--ctp-mantle) !important;
      --zen-main-browser-background-toolbar: var(--ctp-mantle) !important;
      --zen-main-browser-background-old: var(--ctp-mantle) !important;
      --zen-main-browser-background-toolbar-old: var(--ctp-mantle) !important;
    }

    :root:not([zen-compact-mode="true"]) #navigator-toolbox {
      background-color: var(--ctp-mantle) !important;
    }
    :root:not([zen-compact-mode="true"]) #navigator-toolbox :is(#zen-sidebar-top-buttons, #zen-sidebar-foot-buttons) {
      background-color: var(--ctp-mantle) !important;
    }

    /* The rounded wrapper is visible as the frame around a page. Match it to the
       sidebar; the page content remains painted by the site itself. */
    #tabbrowser-tabpanels .browserSidebarContainer {
      background-color: var(--sidebar-background-color) !important;
    }
    #tabbrowser-tabpanels .browserSidebarContainer.deck-selected browser[type="content"] {
      border: 1px solid #373445 !important;
      border-radius: 12px !important;
      box-sizing: border-box !important;
    }

    /* Use Mocha Base for Zen's empty-window canvas. */
    :root[zen-has-empty-tab="true"] #tabbrowser-tabpanels .browserSidebarContainer {
      background-color: var(--ctp-base) !important;
    }

    /* ---- Mauve buttons -----------------------------------------------------------
       Zia draws back/forward/reload/stop as ::before/::after glyphs that read
       --toolbarbutton-icon-fill, and the sidebar toggle, menu and tab-list buttons read
       it too. Zia sets that variable on ancestors, so set it on the buttons themselves
       (a value on the element beats an inherited one). */
    :is(toolbar, toolbarpaletteitem, #zen-sidebar-top-buttons, #zen-sidebar-foot-buttons) .toolbarbutton-1 {
      --toolbarbutton-icon-fill: var(--ctp-mauve) !important;
    }
    #zen-library-button .zen-library-sprite::before {
      -moz-context-properties: fill, fill-opacity;
      fill: var(--ctp-mauve) !important;
    }

    /* App menu labels in lighter mauve, with its icons in regular mauve. */
    #appMenu-popup .subviewbutton {
      color: var(--ctp-mauve-text) !important;
    }
    #appMenu-popup .subviewbutton.toolbarbutton-1 {
      --toolbarbutton-icon-fill: var(--ctp-mauve) !important;
    }
    #appMenu-popup .subviewbutton :is(.toolbarbutton-icon, .menu-iconic-icon) {
      fill: var(--ctp-mauve) !important;
      color: var(--ctp-mauve) !important;
    }

    /* "+ New Tab": Zia fades the icon to 0.6 */
    :root :is(#tabs-newtab-button, #vertical-tabs-newtab-button) > :is(.toolbarbutton-icon, .toolbarbutton-text) {
      fill: var(--ctp-mauve) !important;
      color: var(--ctp-mauve-text) !important;
      opacity: 1 !important;
    }

    /* Sidebar labels use a lighter mauve so they stay readable against Mocha. */
    :root :is(.tab-label, .zen-workspace-name, #zen-sidebar-foot-buttons .toolbarbutton-text) {
      color: var(--ctp-mauve-text) !important;
    }

    /* Zia's "Dim asleep tabs" fades unloaded tabs with filter: opacity() on the icon, the
       icon stack and the label, and an unloaded Essential's tile (.tab-background) on top
       of that. Undo all of those for Essentials only, so other tabs still dim. */
    :root .tabbrowser-tab[zen-essential][pending]:not([selected], [visuallyselected]) :is(
      .tab-icon-stack, .tab-icon-image, .tab-label-container, .tab-content
    ),
    :root .tabbrowser-tab[zen-essential][pending]:not([selected], [visuallyselected]) > .tab-stack > .tab-background,
    :root .tabbrowser-tab[zen-essential] {
      filter: none !important;
      opacity: 1 !important;
    }

    /* The "Space" name, and the name of every folder that has no colour picked, in mauve.
       Zia sets both to white with !important (a picked folder colour tints its name
       instead, which this leaves alone), so stack :root and dummy :not(#id)s to out-rank
       those selectors. Folder icons and the chevron follow --zia-folder-swatch /
       currentColor, set below. */
    /* With zia.sidebar.space-label = "list" the name is Zen's own indicator sitting above
       the tabs, outside Zia's #zia-workspace-slot, so a rule scoped to that slot misses it.
       Match the indicator wherever it is (top row pill or list heading). */
    :root:root:root #zia-space-label,
    :root:root:root .zen-current-workspace-indicator,
    :root:root:root .zen-current-workspace-indicator-name,
    :root:root:root .zen-current-workspace-indicator-name * {
      color: var(--ctp-mauve) !important;
    }
    :root:not(#a):not(#b):not(#c) zen-folder:not([zia-folder-color]) > .tab-group-label-container > label,
    :root:not(#a):not(#b):not(#c) zen-folder:not([zia-folder-color]):is(:hover, [collapsed]) > .tab-group-label-container > label {
      color: var(--ctp-mauve) !important;
    }

    /* Folders: Zia colours a folder from --zia-folder-swatch, which is white until you
       pick a colour (that sets zia-folder-color on the folder). Default only the folders
       with no colour picked to mauve; picking any colour in Zia still works as usual. */
    :root zen-folder:not([zia-folder-color]) {
      --zia-folder-swatch: var(--ctp-mauve) !important;
    }
    /* Folder artwork (the icon in the folder row), set directly because Zia reads its own
       swatch variable in places a parent value doesn't reach. Only folders with no colour
       picked, so a colour chosen in Zia still shows. (The label colour is handled above.) */
    :root #zen-workspaces-button zen-folder:not([zia-folder-color]) > .tab-group-label-container .tab-group-folder-icon {
      --fi-accent: var(--ctp-mauve) !important;
      color: var(--ctp-mauve) !important;
      fill: var(--ctp-mauve) !important;
    }
    :root #zen-workspaces-button zen-folder:not([zia-folder-color]) > .tab-group-label-container .tab-group-folder-icon :is(svg, image, .zia-fi) {
      --fi-accent: var(--ctp-mauve) !important;
      color: var(--ctp-mauve) !important;
      fill: var(--ctp-mauve) !important;
    }

    /* Bottom row: library, spaces, tab list, + . Zia fades these to 0.4 opacity. */
    :root :is(#zen-sidebar-foot-buttons, #zen-workspaces-button) :is(.toolbarbutton-icon, .toolbarbutton-badge-stack, .zen-workspaces-actions, .zen-library-sprite),
    :root #alltabs-button .toolbarbutton-icon {
      fill: var(--ctp-mauve) !important;
      stroke: var(--ctp-mauve) !important;
      color: var(--ctp-mauve) !important;
      opacity: 0.85 !important;
    }

    /* Bottom row size. Zia pins --zen-toolbar-button-size (and the library sprite) to
       16px with !important on #zen-sidebar-foot-buttons; beat it with :root and bump
       the icons themselves too. Zia's default is 16px, so 22px is ~35% bigger. */
    :root #zen-sidebar-foot-buttons {
      --zen-toolbar-button-size: 22px !important;
    }
    :root #zen-sidebar-foot-buttons #zen-library-button {
      padding: 5px !important;
    }
    :root #zen-sidebar-foot-buttons toolbarbutton {
      padding: 4px 6px !important;
    }
    :root #zen-sidebar-foot-buttons #zen-library-button {
      --zen-library-sprite-size: 22px !important;
    }
    :root #zen-sidebar-foot-buttons #zen-library-button .zen-library-sprite {
      width: 22px !important;
      height: 22px !important;
      background-size: 22px 22px !important;
    }
    :root #zen-sidebar-foot-buttons toolbarbutton :is(.toolbarbutton-icon, .toolbarbutton-badge-stack) {
      width: 22px !important;
      height: 22px !important;
    }
    /* Zia pins the footer toolbar to 16px. Size Create New itself so it matches the
       22px library sprite, regardless of the parent's Zia rule. */
    :root #zen-sidebar-foot-buttons #zen-create-new-button {
      --zen-toolbar-button-size: 22px !important;
      --toolbarbutton-icon-size: 22px !important;
    }
    :root #zen-sidebar-foot-buttons #zen-create-new-button .toolbarbutton-icon {
      min-width: 22px !important;
      min-height: 22px !important;
      width: 22px !important;
      height: 22px !important;
      /* The plus.svg has generous empty space in its viewBox, so the visible
         plus stays smaller than the library sprite even at the same box size. */
      transform: scale(1.5) !important;
      transform-origin: center !important;
    }

    /* Taller top toolbar strip (Zia defaults: toolbar 40px, address bar 31px). */
    :root {
      --zia-toolbar-height: 48px !important;
      --zia-urlbar-height: 36px !important;
    }
  '';
}
