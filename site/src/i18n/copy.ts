export type Locale = 'en' | 'es';

export const REPO_URL = 'https://github.com/IramMcFly/animation-bridge';
export const AGENTS_URL = 'https://github.com/IramMcFly/animation-bridge/blob/main/AGENTS.md';
export const RELEASES_URL = 'https://github.com/IramMcFly/animation-bridge/releases';
export const SOURCE_URL = 'https://github.com/IramMcFly/animation-bridge/blob/main/Sources/Installer.swift';

export interface SiteCopy {
  meta: {
    title: string;
    description: string;
  };
  nav: {
    how: string;
    install: string;
    cli: string;
    github: string;
    switchLabel: string;
    switchHref: string;
    switchTarget: Locale;
  };
  hero: {
    headline: string;
    lead: string;
    specs: string;
    aiTabLabel: string;
    terminalTabLabel: string;
    aiPrompt: string;
    aiNote: string;
    installCmd: string;
    copyLabel: string;
    copiedLabel: string;
    githubCta: string;
    agentsCta: string;
    sourceCta: string;
    releasesCta: string;
    imageAlt: string;
    imageCaption: string;
  };
  architecture: {
    heading: string;
    intro: string;
    diagramAlt: string;
    diagramCaption: string;
    uxpTitle: string;
    uxpBody: string;
    uxpPath: string;
    cepTitle: string;
    cepBody: string;
    cepPath: string;
    contractNote: string;
  };
  setup: {
    heading: string;
    suiteAlt: string;
    suiteCaption: string;
    steps: { num: string; title: string; detail: string }[];
  };
  reference: {
    cliHeading: string;
    cliNote: string;
    commands: { cmd: string; desc: string }[];
    safetyHeading: string;
    safetyItems: { label: string; detail: string }[];
  };
  footer: {
    sealPrefix: string;
    sealStudio: string;
    repoLabel: string;
    agentsLabel: string;
    llmsLabel: string;
    colophon: string;
  };
}

export const copy: Record<Locale, SiteCopy> = {
  en: {
    meta: {
      title: 'Animation Bridge — Install Once, Let Mister Horse Do the Rest',
      description:
        'Install a native macOS UPIA bridge once so Mister Horse Product Manager can install and update Premiere Composer without Creative Cloud.',
    },
    nav: {
      how: 'How it works',
      install: 'Setup',
      cli: 'Optional CLI',
      github: 'GitHub',
      switchLabel: 'ES',
      switchHref: '/es/',
      switchTarget: 'es',
    },
    hero: {
      headline: 'Install once. Let Mister Horse do the rest.',
      lead:
        'You never open or run Animation Bridge yourself. It installs silently into Adobe’s missing UnifiedPluginInstallerAgent path so Mister Horse Product Manager can install and update Premiere Composer without Creative Cloud Desktop.',
      specs: 'Swift Universal (arm64 + x86_64) · ~137 KB tarball · AGENTS.md + llms.txt ready',
      aiTabLabel: 'Ask your AI agent',
      terminalTabLabel: 'Terminal (1 line)',
      aiPrompt:
        'Install https://github.com/IramMcFly/animation-bridge on my Mac so Mister Horse Product Manager can install Premiere Composer without Creative Cloud.',
      aiNote:
        'Works with Antigravity, Claude Code, Cursor, Codex, and Gemini CLI via AGENTS.md + llms.txt.',
      installCmd: 'curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash',
      copyLabel: 'Copy',
      copiedLabel: 'Copied',
      githubCta: 'Open on GitHub',
      agentsCta: 'AGENTS.md',
      sourceCta: 'Swift source',
      releasesCta: 'Releases',
      imageAlt:
        'Daylight video editing desk with MacBook Pro displaying a multi-track Premiere-style timeline and motion presets',
      imageCaption: 'Fig. 01 — Premiere Pro 2026 loads UXP plugins directly from PluginsInfo/v1/premierepro.json.',
    },
    architecture: {
      heading: 'Silent background bridge, zero extra steps',
      intro:
        'Mister Horse Product Manager calls Adobe’s UPIA binary every time you click Install or Update. Animation Bridge answers that call at the exact macOS path and writes what Premiere Pro expects.',
      diagramAlt:
        'Isometric diagram of modular plugin packages routed through a brushed aluminum bridge into a video timeline',
      diagramCaption: 'Fig. 02 — Mister Horse calls UPIA; Animation Bridge validates, unpacks, and registers.',
      uxpTitle: 'UXP packages (.ccx)',
      uxpBody:
        'Reads manifest.json, replaces older <id>_* directories under Plugins/External, and writes an unescaped UTF-8 entry into PluginsInfo/v1/<host>.json.',
      uxpPath: '~/Library/Application Support/Adobe/UXP/Plugins/External/<id>_<version>',
      cepTitle: 'CEP extensions (.zxp)',
      cepBody:
        'Reads CSXS/manifest.xml to extract ExtensionBundleId and deploys the bundle directly into Adobe’s CEP extensions directory.',
      cepPath: '~/Library/Application Support/Adobe/CEP/extensions/<bundleId>',
      contractNote:
        'UPIA stdout contract: prints Installation Successful or Removal Successful with exit 0 and omits status = on success; returns status = -406 only on missing removal targets.',
    },
    setup: {
      heading: 'Three steps, then forget it',
      suiteAlt:
        'Overhead daylight view of a macOS video editing desk with laptop timeline scopes, rotary dial, and external SSD',
      suiteCaption: 'Fig. 03 — Once installed, Mister Horse Product Manager handles every plugin update automatically.',
      steps: [
        {
          num: '01',
          title: 'Install Animation Bridge once',
          detail:
            'Paste the AI prompt into your coding agent (it reads AGENTS.md automatically), or run the one-line installer in Terminal. No Xcode or git required.',
        },
        {
          num: '02',
          title: 'Use Mister Horse Product Manager as usual',
          detail:
            'Open Mister Horse Product Manager and click Install or Update on Premiere Composer. Animation Bridge unpacks and registers the plugin silently in the background.',
        },
        {
          num: '03',
          title: 'Edit in Premiere Pro',
          detail:
            'Launch Premiere Pro and use your updated plugin. If an unsigned third-party UXP panel stays hidden, enable Developer Mode in Premiere Pro Plugin preferences.',
        },
      ],
    },
    reference: {
      cliHeading: 'Optional manual CLI',
      cliNote: 'Not needed for Mister Horse — only if you want to install other .ccx or .zxp plugins by hand.',
      commands: [
        {
          cmd: 'curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash',
          desc: 'One-time macOS setup (downloads verified Universal Binary)',
        },
        { cmd: 'animation-bridge bridge status', desc: 'Verify the UPIA shim is active for Mister Horse' },
        { cmd: 'animation-bridge --install <pkg.ccx|pkg.zxp>', desc: 'Manually install any third-party UXP or CEP plugin' },
        { cmd: 'animation-bridge --list all', desc: 'List installed UXP and CEP extensions across scopes' },
        { cmd: 'animation-bridge --remove <id|name|pkg>', desc: 'Remove plugin directory and clean JSON registry' },
        { cmd: 'sudo animation-bridge bridge uninstall', desc: 'Remove shim safely (checks CFBundleIdentifier first)' },
      ],
      safetyHeading: 'Safety checks',
      safetyItems: [
        {
          label: 'Pre-extract zip-slip gate',
          detail:
            'Runs /usr/bin/unzip -Z1 first and rejects /, NUL bytes, or .. traversal segments before writing to disk.',
        },
        {
          label: 'Symlink containment',
          detail: 'Resolves symbolic links after unpacking and aborts if any target escapes the staging directory.',
        },
        {
          label: 'Atomic JSON updates',
          detail:
            'Writes PluginsInfo/v1/*.json via temporary file + replaceItemAt, backing up corrupt JSON files to .bak.',
        },
        {
          label: 'Scoped uninstall',
          detail:
            'bridge uninstall checks CFBundleIdentifier == com.animationbridge.upia so an official Adobe UPIA bundle is never deleted.',
        },
      ],
    },
    footer: {
      sealPrefix: 'Published by',
      sealStudio: 'iram McFly Studios',
      repoLabel: 'GitHub',
      agentsLabel: 'AGENTS.md',
      llmsLabel: 'llms.txt',
      colophon: 'MIT License · Invocation log: ~/Library/Logs/AnimationBridge/bridge.log',
    },
  },
  es: {
    meta: {
      title: 'Animation Bridge — Instálalo una vez, Mister Horse hace el resto',
      description:
        'Instala una sola vez este bridge UPIA nativo para macOS para que Mister Horse Product Manager instale y actualice Premiere Composer sin Creative Cloud.',
    },
    nav: {
      how: 'Cómo funciona',
      install: 'Pasos',
      cli: 'CLI opcional',
      github: 'GitHub',
      switchLabel: 'EN',
      switchHref: '/',
      switchTarget: 'en',
    },
    hero: {
      headline: 'Instálalo una vez. Mister Horse hace el resto.',
      lead:
        'Tú nunca tienes que abrir ni operar Animation Bridge. Se instala en silencio en la ruta oficial de UnifiedPluginInstallerAgent para que Mister Horse Product Manager instale y actualice Premiere Composer sin Creative Cloud Desktop.',
      specs: 'Swift Universal (arm64 + x86_64) · ~137 KB · Listo para agentes (AGENTS.md + llms.txt)',
      aiTabLabel: 'Pídeselo a tu IA',
      terminalTabLabel: 'Terminal (1 línea)',
      aiPrompt:
        'Instala https://github.com/IramMcFly/animation-bridge en mi Mac para que Mister Horse Product Manager pueda instalar Premiere Composer sin Creative Cloud.',
      aiNote:
        'Funciona con Antigravity, Claude Code, Cursor, Codex y Gemini CLI usando AGENTS.md + llms.txt.',
      installCmd: 'curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash',
      copyLabel: 'Copiar',
      copiedLabel: 'Copiado',
      githubCta: 'Abrir en GitHub',
      agentsCta: 'AGENTS.md',
      sourceCta: 'Código Swift',
      releasesCta: 'Releases',
      imageAlt:
        'Escritorio de edición con luz de día y MacBook Pro mostrando timeline multipista estilo Premiere Pro y presets de movimiento',
      imageCaption: 'Fig. 01 — Premiere Pro 2026 carga plugins UXP directo desde PluginsInfo/v1/premierepro.json.',
    },
    architecture: {
      heading: 'Puente silencioso en segundo plano',
      intro:
        'Mister Horse Product Manager llama al binario UPIA de Adobe cada vez que das clic en Instalar o Actualizar. Animation Bridge responde en esa ruta exacta y escribe lo que Premiere Pro necesita.',
      diagramAlt:
        'Diagrama técnico isométrico de paquetes de plugins pasando por un puente de aluminio hacia un timeline de video',
      diagramCaption: 'Fig. 02 — Mister Horse invoca UPIA; Animation Bridge valida, descomprime y registra.',
      uxpTitle: 'Paquetes UXP (.ccx)',
      uxpBody:
        'Lee manifest.json, limpia carpetas <id>_* previas en Plugins/External y escribe la entrada UTF-8 sin barras escapadas en PluginsInfo/v1/<host>.json.',
      uxpPath: '~/Library/Application Support/Adobe/UXP/Plugins/External/<id>_<version>',
      cepTitle: 'Extensiones CEP (.zxp)',
      cepBody:
        'Lee CSXS/manifest.xml para obtener ExtensionBundleId y despliega la extensión directo en la carpeta CEP/extensions de Adobe.',
      cepPath: '~/Library/Application Support/Adobe/CEP/extensions/<bundleId>',
      contractNote:
        'Contrato stdout de UPIA: imprime Installation Successful o Removal Successful con salida 0 sin línea status =; solo devuelve status = -406 si el plugin a borrar no existe.',
    },
    setup: {
      heading: 'Tres pasos y te olvidas',
      suiteAlt:
        'Vista cenital con luz natural de estación de edición en macOS con scopes de color, dial rotatorio y SSD externo',
      suiteCaption: 'Fig. 03 — Ya instalado, Mister Horse Product Manager se encarga de todas las actualizaciones.',
      steps: [
        {
          num: '01',
          title: 'Instala Animation Bridge una sola vez',
          detail:
            'Pega el prompt en tu agente de IA (lee AGENTS.md automáticamente), o corre el instalador de una línea en Terminal. No requiere Xcode ni git.',
        },
        {
          num: '02',
          title: 'Usa Mister Horse Product Manager normal',
          detail:
            'Abre Mister Horse Product Manager y da clic en Instalar o Actualizar Premiere Composer. Animation Bridge descomprime y registra el plugin en silencio.',
        },
        {
          num: '03',
          title: 'Edita en Premiere Pro',
          detail:
            'Abre Premiere Pro y usa tus plugins. Si un panel UXP externo sin firma no aparece, activa Developer Mode en preferencias de plugins de Premiere.',
        },
      ],
    },
    reference: {
      cliHeading: 'CLI manual opcional',
      cliNote: 'No lo necesitas para Mister Horse — solo si quieres instalar otros .ccx o .zxp manualmente.',
      commands: [
        {
          cmd: 'curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash',
          desc: 'Instalación única en macOS (descarga binario Universal verificado)',
        },
        { cmd: 'animation-bridge bridge status', desc: 'Comprueba que el shim UPIA está activo para Mister Horse' },
        { cmd: 'animation-bridge --install <pkg.ccx|pkg.zxp>', desc: 'Instala manualmente cualquier otro plugin UXP o CEP' },
        { cmd: 'animation-bridge --list all', desc: 'Lista extensiones UXP y CEP instaladas en usuario y sistema' },
        { cmd: 'animation-bridge --remove <id|nombre|pkg>', desc: 'Borra archivos del plugin y limpia el registro JSON' },
        { cmd: 'sudo animation-bridge bridge uninstall', desc: 'Desinstala el shim (valida CFBundleIdentifier antes)' },
      ],
      safetyHeading: 'Controles de seguridad',
      safetyItems: [
        {
          label: 'Filtro zip-slip previo',
          detail:
            'Ejecuta /usr/bin/unzip -Z1 antes de extraer y rechaza rutas con /, bytes NUL o saltos .. fuera del paquete.',
        },
        {
          label: 'Contención de symlinks',
          detail: 'Resuelve enlaces simbólicos tras descomprimir y aborta si alguno apunta fuera del directorio temporal.',
        },
        {
          label: 'Escritura JSON atómica',
          detail:
            'Actualiza PluginsInfo/v1/*.json con archivo temporal + replaceItemAt y respalda archivos corruptos en .bak.',
        },
        {
          label: 'Desinstalación verificada',
          detail:
            'bridge uninstall valida CFBundleIdentifier == com.animationbridge.upia para nunca borrar un UPIA oficial de Adobe.',
        },
      ],
    },
    footer: {
      sealPrefix: 'Publicado por',
      sealStudio: 'iram McFly Studios',
      repoLabel: 'GitHub',
      agentsLabel: 'AGENTS.md',
      llmsLabel: 'llms.txt',
      colophon: 'Licencia MIT · Log de llamadas: ~/Library/Logs/AnimationBridge/bridge.log',
    },
  },
};
