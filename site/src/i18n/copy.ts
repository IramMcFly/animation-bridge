export type Locale = 'en' | 'es';

export interface SiteCopy {
  meta: {
    title: string;
    description: string;
  };
  nav: {
    installCta: string;
    switchLabel: string;
    switchHref: string;
    switchTarget: Locale;
  };
  hero: {
    eyebrow: string;
    title: string;
    tagline: string;
    pills: string[];
    installCmd: string;
    copyLabel: string;
    copiedLabel: string;
  };
  compare: {
    heading: string;
    beforeLabel: string;
    beforeText: string;
    afterLabel: string;
    afterText: string;
  };
  how: {
    heading: string;
    steps: { num: string; title: string; body: string }[];
  };
  usage: {
    heading: string;
    commands: { cmd: string; desc: string }[];
  };
  safety: {
    heading: string;
    cards: { title: string; body: string }[];
  };
  footer: {
    sealPrefix: string;
    sealStudio: string;
    license: string;
  };
}

export const copy: Record<Locale, SiteCopy> = {
  en: {
    meta: {
      title: 'Animation Bridge — Native macOS UPIA Shim & Plugin Installer',
      description:
        'Install Adobe UXP (.ccx) and CEP (.zxp) plugins like Mister Horse Premiere Composer without Adobe Creative Cloud Desktop.',
    },
    nav: {
      installCta: 'Quick Install',
      switchLabel: 'ES',
      switchHref: '/es/',
      switchTarget: 'es',
    },
    hero: {
      eyebrow: 'macOS Native UPIA Bridge',
      title: 'Animation Bridge',
      tagline:
        'No Creative Cloud Desktop. One ~200 KB Swift binary that handles Adobe UPIA calls and installs .ccx and .zxp plugins cleanly.',
      pills: ['~200 KB Swift', 'Zero Dependencies', 'UXP (.ccx) + CEP (.zxp)', 'macOS arm64 / x86_64'],
      installCmd: 'git clone <repo-url> animation-bridge && cd animation-bridge && ./install.sh',
      copyLabel: 'Copy',
      copiedLabel: 'Copied',
    },
    compare: {
      heading: 'Why it exists',
      beforeLabel: 'Before',
      beforeText:
        'Plugin managers like Mister Horse shell out to Adobe UnifiedPluginInstallerAgent (UPIA). Without Creative Cloud Desktop installed, updates fail and Premiere Pro stays stuck on legacy CEP builds.',
      afterLabel: 'After',
      afterText:
        'Animation Bridge drops into Adobe’s exact UPIA bundle path. Product managers call it transparently, packages unpack safely, and Premiere Pro 2026 loads the latest UXP build.',
    },
    how: {
      heading: 'How it works',
      steps: [
        {
          num: '01',
          title: 'Intercepts UPIA calls',
          body: 'Installs a lightweight UnifiedPluginInstallerAgent.app shim under /Library/Application Support/Adobe/... matching Adobe’s CLI flags and stdout contract.',
        },
        {
          num: '02',
          title: 'Validates & unpacks',
          body: 'Inspects archive headers with unzip -Z1 before extraction, rejects zip-slip paths and escaping symlinks, and detects UXP or CEP manifests automatically.',
        },
        {
          num: '03',
          title: 'Registers atomically',
          body: 'Places UXP files into Plugins/External and atomically updates PluginsInfo/v1/<host>.json, or deploys CEP extensions directly to CEP/extensions/.',
        },
      ],
    },
    usage: {
      heading: 'CLI Reference',
      commands: [
        { cmd: './install.sh', desc: 'Build, run self-tests, and install the UPIA shim (macOS)' },
        { cmd: 'animation-bridge --install <pkg.ccx|pkg.zxp>', desc: 'Unpack and register any UXP or CEP plugin' },
        { cmd: 'animation-bridge --list all', desc: 'List all installed UXP and CEP extensions' },
        { cmd: 'animation-bridge --remove <id|name>', desc: 'Uninstall plugin files and clean JSON registry' },
        { cmd: 'animation-bridge bridge status', desc: 'Verify shim bundle, symlink, and installed plugin counts' },
        { cmd: 'sudo make uninstall', desc: 'Safely remove only if owned by com.animationbridge.upia' },
      ],
    },
    safety: {
      heading: 'Safety & Guarantees',
      cards: [
        {
          title: 'Zip-slip Guard',
          body: 'Rejects absolute paths, NUL bytes, and .. traversal entries before a single file hits disk.',
        },
        {
          title: 'Symlink Containment',
          body: 'Resolves extracted symbolic links and blocks any target pointing outside the staging directory.',
        },
        {
          title: 'Atomic Registry Writes',
          body: 'Updates PluginsInfo/v1/*.json via temporary staging and replaceItemAt, backing up corrupt files.',
        },
        {
          title: 'Ownership-checked Uninstall',
          body: 'Verifies CFBundleIdentifier == com.animationbridge.upia before touching the UPIA bundle.',
        },
      ],
    },
    footer: {
      sealPrefix: 'Crafted by',
      sealStudio: 'iram McFly Studios',
      license: 'MIT License · Logs: ~/Library/Logs/AnimationBridge/bridge.log',
    },
  },
  es: {
    meta: {
      title: 'Animation Bridge — Bridge UPIA nativo e instalador CCX/ZXP para macOS',
      description:
        'Instala plugins Adobe UXP (.ccx) y CEP (.zxp) como Mister Horse Premiere Composer sin instalar Adobe Creative Cloud Desktop.',
    },
    nav: {
      installCta: 'Instalación rápida',
      switchLabel: 'EN',
      switchHref: '/',
      switchTarget: 'en',
    },
    hero: {
      eyebrow: 'Bridge UPIA nativo para macOS',
      title: 'Animation Bridge',
      tagline:
        'Sin Creative Cloud Desktop. Un binario nativo en Swift (~200 KB) que responde llamadas UPIA e instala paquetes .ccx y .zxp de forma limpia.',
      pills: ['~200 KB Swift', 'Cero dependencias', 'UXP (.ccx) + CEP (.zxp)', 'macOS arm64 / x86_64'],
      installCmd: 'git clone <repo-url> animation-bridge && cd animation-bridge && ./install.sh',
      copyLabel: 'Copiar',
      copiedLabel: 'Copiado',
    },
    compare: {
      heading: 'Por qué existe',
      beforeLabel: 'Antes',
      beforeText:
        'Gestores como Mister Horse llaman a Adobe UnifiedPluginInstallerAgent (UPIA). Sin Creative Cloud Desktop instalado o compatible, las actualizaciones fallan y Premiere queda atorado en CEP antiguo.',
      afterLabel: 'Después',
      afterText:
        'Animation Bridge ocupa la ruta exacta de UPIA en macOS. El gestor lo invoca de forma transparente, descomprime con seguridad y Premiere Pro 2026 carga la versión UXP más reciente.',
    },
    how: {
      heading: 'Cómo funciona',
      steps: [
        {
          num: '01',
          title: 'Intercepta llamadas UPIA',
          body: 'Instala el shim UnifiedPluginInstallerAgent.app en /Library/Application Support/Adobe/... respetando flags y salida estándar que espera Adobe.',
        },
        {
          num: '02',
          title: 'Valida y descomprime',
          body: 'Inspecciona el archivo con unzip -Z1 antes de extraer, bloquea rutas zip-slip o symlinks externos y detecta manifiestos UXP o CEP automáticamente.',
        },
        {
          num: '03',
          title: 'Registra de forma atómica',
          body: 'Coloca UXP en Plugins/External y actualiza PluginsInfo/v1/<host>.json sin corrupción, o despliega extensiones CEP directo en CEP/extensions/.',
        },
      ],
    },
    usage: {
      heading: 'Uso por CLI',
      commands: [
        { cmd: './install.sh', desc: 'Compila, corre pruebas e instala el shim UPIA (macOS)' },
        { cmd: 'animation-bridge --install <pkg.ccx|pkg.zxp>', desc: 'Descomprime y registra cualquier plugin UXP o CEP' },
        { cmd: 'animation-bridge --list all', desc: 'Lista todos los plugins UXP y CEP instalados' },
        { cmd: 'animation-bridge --remove <id|nombre>', desc: 'Desinstala archivos y limpia el registro JSON' },
        { cmd: 'animation-bridge bridge status', desc: 'Verifica estado del shim, symlink y conteo de plugins' },
        { cmd: 'sudo make uninstall', desc: 'Desinstala solo si el bundle pertenece a com.animationbridge.upia' },
      ],
    },
    safety: {
      heading: 'Seguridad y garantías',
      cards: [
        {
          title: 'Protección Zip-slip',
          body: 'Rechaza rutas absolutas, bytes NUL y saltos .. antes de escribir un solo archivo en disco.',
        },
        {
          title: 'Control de Symlinks',
          body: 'Resuelve enlaces simbólicos tras descomprimir y bloquea cualquier destino fuera del directorio temporal.',
        },
        {
          title: 'Escritura atómica',
          body: 'Actualiza PluginsInfo/v1/*.json vía archivo temporal y replaceItemAt, respaldando JSON corruptos.',
        },
        {
          title: 'Desinstalación segura',
          body: 'Verifica CFBundleIdentifier == com.animationbridge.upia antes de borrar el bundle UPIA.',
        },
      ],
    },
    footer: {
      sealPrefix: 'Creado por',
      sealStudio: 'iram McFly Studios',
      license: 'Licencia MIT · Logs: ~/Library/Logs/AnimationBridge/bridge.log',
    },
  },
};
