export type Locale = 'en' | 'es';

export const REPO_URL = 'https://github.com/IramMcFly/animation-bridge';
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
    installCmd: string;
    copyLabel: string;
    copiedLabel: string;
    githubCta: string;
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
    commands: { cmd: string; desc: string }[];
    safetyHeading: string;
    safetyItems: { label: string; detail: string }[];
  };
  footer: {
    sealPrefix: string;
    sealStudio: string;
    repoLabel: string;
    colophon: string;
  };
}

export const copy: Record<Locale, SiteCopy> = {
  en: {
    meta: {
      title: 'Animation Bridge — Native macOS UPIA Shim & Plugin Installer',
      description:
        'Install Premiere Pro UXP (.ccx) and CEP (.zxp) plugins from Mister Horse Product Manager or CLI without Creative Cloud Desktop.',
    },
    nav: {
      how: 'Architecture',
      install: 'Install',
      cli: 'CLI',
      github: 'GitHub',
      switchLabel: 'ES',
      switchHref: '/es/',
      switchTarget: 'es',
    },
    hero: {
      headline: 'Install Premiere plugins without Creative Cloud.',
      lead:
        'Third-party installers like Mister Horse Product Manager rely on Adobe’s UnifiedPluginInstallerAgent (UPIA) to unpack .ccx files. When Creative Cloud is missing or incompatible, updates stall on old CEP builds. Animation Bridge fills that single path with a compiled Swift binary.',
      specs: 'Swift arm64 · 207 KB · macOS · UXP (.ccx) & CEP (.zxp)',
      installCmd: 'curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash',
      copyLabel: 'Copy',
      copiedLabel: 'Copied',
      githubCta: 'Open on GitHub',
      sourceCta: 'Inspect Swift source',
      releasesCta: 'Releases',
      imageAlt: 'Daylight video editing desk with MacBook Pro displaying a multi-track Premiere-style timeline and motion presets',
      imageCaption: 'Fig. 01 — Premiere Pro 2026 loads UXP plugins directly from PluginsInfo/v1/premierepro.json.',
    },
    architecture: {
      heading: 'Two package formats, one native shim',
      intro:
        'Animation Bridge occupies Adobe’s UPIA bundle location under /Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/ and routes each package to its host registry.',
      diagramAlt: 'Isometric diagram of modular plugin packages routed through a brushed aluminum bridge into a video timeline',
      diagramCaption: 'Fig. 02 — Package validation, extraction, and host registration flow.',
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
      heading: 'Setup on macOS',
      suiteAlt: 'Overhead daylight view of a macOS video editing desk with laptop timeline scopes, rotary dial, and external SSD',
      suiteCaption: 'Fig. 03 — Local CLI shim and logs require no Creative Cloud background services.',
      steps: [
        {
          num: '01',
          title: 'Download or compile',
          detail: 'Run the one-line installer. It downloads the verified Universal macOS binary from GitHub Releases with zero Xcode tools required, or compiles locally inside a cloned repo.',
        },
        {
          num: '02',
          title: 'Install the UPIA bundle',
          detail: 'Grants sudo once to write UnifiedPluginInstallerAgent.app and link /usr/local/bin/animation-bridge.',
        },
        {
          num: '03',
          title: 'Update inside Mister Horse or CLI',
          detail: 'Click Install or Update in Mister Horse Product Manager, or pass any .ccx/.zxp file directly to animation-bridge --install.',
        },
        {
          num: '04',
          title: 'Open Premiere Pro',
          detail: 'Verify with animation-bridge --list all. If an unsigned third-party UXP panel stays hidden, enable Developer Mode in Premiere Pro Plugin preferences.',
        },
      ],
    },
    reference: {
      cliHeading: 'CLI specification',
      commands: [
        { cmd: 'curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash', desc: 'Download verified Universal Binary and install UPIA shim' },
        { cmd: 'animation-bridge --install <pkg.ccx|pkg.zxp>', desc: 'Validate, unpack, and register UXP or CEP plugin' },
        { cmd: 'animation-bridge --list all', desc: 'List installed UXP and CEP extensions across scopes' },
        { cmd: 'animation-bridge --remove <id|name|pkg>', desc: 'Remove plugin directory and clean JSON registry' },
        { cmd: 'animation-bridge bridge status', desc: 'Check shim bundle ownership, symlink, and counts' },
        { cmd: 'sudo make uninstall', desc: 'Remove shim safely (checks CFBundleIdentifier first)' },
      ],
      safetyHeading: 'Safety checks',
      safetyItems: [
        {
          label: 'Pre-extract zip-slip gate',
          detail: 'Runs /usr/bin/unzip -Z1 first and rejects /, NUL bytes, or .. traversal segments before writing to disk.',
        },
        {
          label: 'Symlink containment',
          detail: 'Resolves symbolic links after unpacking and aborts if any target escapes the staging directory.',
        },
        {
          label: 'Atomic JSON updates',
          detail: 'Writes PluginsInfo/v1/*.json via temporary file + replaceItemAt, backing up corrupt JSON files to .bak.',
        },
        {
          label: 'Scoped uninstall',
          detail: 'bridge uninstall checks CFBundleIdentifier == com.animationbridge.upia so an official Adobe UPIA bundle is never deleted.',
        },
      ],
    },
    footer: {
      sealPrefix: 'Published by',
      sealStudio: 'iram McFly Studios',
      repoLabel: 'View repository on GitHub',
      colophon: 'MIT License · Invocation log: ~/Library/Logs/AnimationBridge/bridge.log',
    },
  },
  es: {
    meta: {
      title: 'Animation Bridge — Shim UPIA nativo e instalador CCX/ZXP para macOS',
      description:
        'Instala plugins UXP (.ccx) y CEP (.zxp) para Premiere Pro desde Mister Horse Product Manager o CLI sin Creative Cloud Desktop.',
    },
    nav: {
      how: 'Arquitectura',
      install: 'Instalar',
      cli: 'CLI',
      github: 'GitHub',
      switchLabel: 'EN',
      switchHref: '/',
      switchTarget: 'en',
    },
    hero: {
      headline: 'Instala plugins de Premiere sin Creative Cloud.',
      lead:
        'Gestores como Mister Horse Product Manager dependen de UnifiedPluginInstallerAgent (UPIA) de Adobe para descomprimir paquetes .ccx. Cuando Creative Cloud falta o es incompatible, las actualizaciones quedan atoradas en versiones CEP antiguas. Animation Bridge ocupa esa ruta exacta con un binario nativo en Swift.',
      specs: 'Swift arm64 · 207 KB · macOS · UXP (.ccx) y CEP (.zxp)',
      installCmd: 'curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash',
      copyLabel: 'Copiar',
      copiedLabel: 'Copiado',
      githubCta: 'Abrir en GitHub',
      sourceCta: 'Revisar código Swift',
      releasesCta: 'Releases',
      imageAlt: 'Escritorio de edición con luz de día y MacBook Pro mostrando timeline multipista estilo Premiere Pro y presets de movimiento',
      imageCaption: 'Fig. 01 — Premiere Pro 2026 carga plugins UXP directo desde PluginsInfo/v1/premierepro.json.',
    },
    architecture: {
      heading: 'Dos formatos de paquete, un solo shim nativo',
      intro:
        'Animation Bridge se instala en la ruta oficial de UPIA bajo /Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/ y dirige cada paquete a su registro correspondiente.',
      diagramAlt: 'Diagrama técnico isométrico de paquetes de plugins pasando por un puente de aluminio hacia un timeline de video',
      diagramCaption: 'Fig. 02 — Flujo de validación, descompresión y registro por host.',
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
      heading: 'Instalación en macOS',
      suiteAlt: 'Vista cenital con luz natural de estación de edición en macOS con scopes de color, dial rotatorio y SSD externo',
      suiteCaption: 'Fig. 03 — El shim local y sus logs funcionan sin procesos en segundo plano de Creative Cloud.',
      steps: [
        {
          num: '01',
          title: 'Descarga o compila',
          detail: 'Ejecuta el instalador en una línea. Baja el binario Universal verificado desde GitHub Releases sin necesitar Xcode, o compila localmente si clonaste el repo.',
        },
        {
          num: '02',
          title: 'Instala el bundle UPIA',
          detail: 'Pide sudo una vez para instalar UnifiedPluginInstallerAgent.app y crear el enlace /usr/local/bin/animation-bridge.',
        },
        {
          num: '03',
          title: 'Actualiza desde Mister Horse o CLI',
          detail: 'Da clic en Instalar o Actualizar dentro de Mister Horse Product Manager, o pasa cualquier .ccx/.zxp a animation-bridge --install.',
        },
        {
          num: '04',
          title: 'Abre Premiere Pro',
          detail: 'Comprueba con animation-bridge --list all. Si un panel UXP externo sin firma no aparece, activa Developer Mode en preferencias de plugins de Premiere.',
        },
      ],
    },
    reference: {
      cliHeading: 'Especificación CLI',
      commands: [
        { cmd: 'curl -fsSL https://raw.githubusercontent.com/IramMcFly/animation-bridge/main/install.sh | bash', desc: 'Descarga binario Universal verificado e instala el shim UPIA' },
        { cmd: 'animation-bridge --install <pkg.ccx|pkg.zxp>', desc: 'Valida, descomprime y registra cualquier plugin UXP o CEP' },
        { cmd: 'animation-bridge --list all', desc: 'Lista extensiones UXP y CEP instaladas en usuario y sistema' },
        { cmd: 'animation-bridge --remove <id|nombre|pkg>', desc: 'Borra archivos del plugin y limpia el registro JSON' },
        { cmd: 'animation-bridge bridge status', desc: 'Verifica estado del bundle, symlink y conteo de plugins' },
        { cmd: 'sudo make uninstall', desc: 'Desinstala solo si el bundle pertenece a com.animationbridge.upia' },
      ],
      safetyHeading: 'Controles de seguridad',
      safetyItems: [
        {
          label: 'Filtro zip-slip previo',
          detail: 'Ejecuta /usr/bin/unzip -Z1 antes de extraer y rechaza rutas con /, bytes NUL o saltos .. fuera del paquete.',
        },
        {
          label: 'Contención de symlinks',
          detail: 'Resuelve enlaces simbólicos tras descomprimir y aborta si alguno apunta fuera del directorio temporal.',
        },
        {
          label: 'Escritura JSON atómica',
          detail: 'Actualiza PluginsInfo/v1/*.json con archivo temporal + replaceItemAt y respalda archivos corruptos en .bak.',
        },
        {
          label: 'Desinstalación verificada',
          detail: 'bridge uninstall valida CFBundleIdentifier == com.animationbridge.upia para nunca borrar un UPIA oficial de Adobe.',
        },
      ],
    },
    footer: {
      sealPrefix: 'Publicado por',
      sealStudio: 'iram McFly Studios',
      repoLabel: 'Ver repositorio en GitHub',
      colophon: 'Licencia MIT · Log de llamadas: ~/Library/Logs/AnimationBridge/bridge.log',
    },
  },
};
