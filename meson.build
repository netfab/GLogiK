project(
  'GLogiK',
  'cpp',
  default_options: [
    'cpp_std=c++17'
  ],
  license: 'GPL-3',
  meson_version: '>=1.1',
  version: run_command('version.sh', check: true).stdout().strip()
)

cxx = meson.get_compiler('cpp')

cxx.has_header('csignal', required: true)
int_size = cxx.sizeof('int')

#! ---
#! --- Paths
#! ---
#! <<<
    gk_prefix = get_option('prefix')
gk_sysconfdir = get_option('sysconfdir')
    gk_libdir = get_option('libdir')
   gk_sbindir = get_option('sbindir')
    gk_bindir = get_option('bindir')
   gk_datadir = get_option('datadir')

  #! custom paths
  pbm_data_dir = gk_datadir / meson.project_name() / 'pbm'
   qt_data_dir = gk_datadir / meson.project_name() / 'qt'
     gk_docdir = get_option('docdir')
     gk_logdir = get_option('logdir')
udev_rules_dir = get_option('udevrulesdir')

if gk_docdir == ''
  gk_docdir = gk_datadir / 'doc' / meson.project_name()
endif

if gk_logdir == ''
  gk_logdir = '/' / 'var' / 'log' / meson.project_name()
endif

# absolute libdir path for install_rpath
fs_module = import('fs')
gk_libdir_absolute = gk_libdir
if not fs_module.is_absolute(gk_libdir)
  gk_libdir_absolute = gk_prefix / gk_libdir
endif
#! >>>

#! ---
#! --- Build options
#! ---
#! <<<
enable_debug = get_option('debug')

enable_debug_keys = false
enable_debug_gkdbus = false
enable_debug_libusb = false
enable_debug_pbmfont = false
enable_debug_lcd_plugins = false

if enable_debug
  enable_debug_gkdbus = get_option('debug-gkdbus')
  enable_debug_keys = get_option('debug-keys')
  enable_debug_libusb = get_option('debug-libusb')
  enable_debug_pbmfont = get_option('debug-pbmfont')
  enable_debug_lcd_plugins = get_option('debug-lcd-plugins')
endif

glogikd_user = get_option('daemon-user')
glogikd_group = get_option('daemon-group')
glogiks_group = get_option('desktop-service-group')

#! ----------

enable_dbus = get_option('dbus')
enable_hidapi = get_option('hidapi')
enable_notifications = get_option('notifications')
enable_libnotify = get_option('libnotify')
enable_qt6 = get_option('qt6')
enable_systray = get_option('systray')

#! ----------

report = '\nBuild options:\n'
report += '==============\n'
report += '          dbus: ' + enable_dbus.to_string() + '\n'
report += ' notifications: ' + enable_notifications.to_string() + '\n'
report += '     libnotify: ' + enable_libnotify.to_string() + '\n'
report += '        hidapi: ' + enable_hidapi.to_string() + '\n'
report += '           qt6: ' + enable_qt6.to_string() + '\n'
report += '       systray: ' + enable_systray.to_string() + '\n'
message(report)
#! ---
#! --- Build options sanity checks
#! ---
#! <<<

if enable_qt6 and not enable_dbus
  error('dbus required by qt6')
endif

if enable_notifications and not enable_dbus
  error('dbus required by notifications')
endif

if enable_libnotify and not enable_notifications
  error('notifications required by libnotify')
endif

if enable_systray and not enable_qt6
  error('qt6 required by systray')
endif
#! >>>
#! >>>

#! ---
#! --- Dependencies
#! ---
#! <<<
null_dep = dependency('', required: false)

GKDBus_lib_dep = null_dep
dbus_dep = null_dep
glib_dep = null_dep
libnotify_dep = null_dep
ice_dep = null_dep
sm_dep = null_dep
qt_dep = null_dep
hidapi_dep = null_dep
libevdev_dep = null_dep
x11_dep = null_dep
xproto_dep = null_dep
xtst_dep = null_dep

if enable_notifications
  if enable_libnotify
    libnotify_dep = dependency('libnotify', version: '>= 0.8.1', required: true)
         glib_dep = dependency( 'glib-2.0', version: '>=2.88.2', required: true)
  else
    error('notifications via D-Bus only are currently not implemented')
  endif
endif

if enable_dbus
  dbus_dep = dependency('dbus-1', version: '>=1.10.18')

  #! libshared dependencies
  #! don't need sessionManager (ice+SM) if dbus is disabled
  ice_dep = dependency('ice')
  sm_dep = dependency('sm')

  #! service dependencies
  libevdev_dep = dependency('libevdev', required: true)
       x11_dep = dependency('x11',      required: true)
    xproto_dep = dependency('xproto',   required: true)
      xtst_dep = dependency('xtst',     required: true)
  cxx.has_header('X11/X.h', required: true)

  if enable_qt6
    qt_dep = dependency(
      'qt6', modules: ['Core', 'Gui', 'Widgets'],
      include_type: 'system', required: true
    )
    #! compile resource file for systray
    if enable_systray
      qt6_module = import('qt6')
      qrc_source_file = 'data' / 'icons' / 'icons.qrc'
      res_cpp = qt6_module.compile_resources(name: 'resources', sources: qrc_source_file)
    endif
  endif
endif

#! daemon dependencies
if udev_rules_dir == ''
  udev_dep = dependency('udev', required : true)

  #! pkg-config --variable=udevdir udev
  udev_rules_dir = udev_dep.get_variable(pkgconfig : 'udevdir')
  udev_rules_dir = udev_rules_dir / 'rules.d'

  #! drop prefix from udev_rules_dir if found
  if udev_rules_dir.startswith(gk_prefix)
    udev_rules_dir = udev_rules_dir.replace(gk_prefix, '')
  endif

  # drop the system prefix if present.
  if fs_module.is_absolute(udev_rules_dir)
    udev_rules_dir = udev_rules_dir.substring(1)
  endif
endif

libudev_dep = dependency('libudev', required: true)
 libusb_dep = dependency('libusb-1.0', version: '>=1.0.19', required: true)
if enable_hidapi
  hidapi_dep = dependency('hidapi-libusb', version: '>=0.10.0', required: true)
endif

#! ----------

#! ---
#! --- boost dependencies
#! ---
#! <<<
boost_static = false
boost_minimal_version = '>=1.90.0'
boost_dependency_name = 'boost'

thread_dep = dependency('threads')

boost_dep = dependency(
  boost_dependency_name,
  version : boost_minimal_version,
  static : boost_static
)

boost_filesystem_dep = dependency(
  boost_dependency_name,
  modules : ['filesystem'],
  static : boost_static
)

boost_thread_dep = dependency(
  boost_dependency_name,
  modules : ['thread'],
  static : boost_static
)

boost_log_setup_dep = dependency(
  boost_dependency_name,
  modules : ['log_setup'],
  static : boost_static
)

boost_log_dep = dependency(
  boost_dependency_name,
  modules : ['log'],
  static : boost_static
)

boost_program_options_dep = dependency(
  boost_dependency_name,
  modules : ['program_options'],
  static : boost_static
)

boost_serialization_dep = dependency(
  boost_dependency_name,
  modules : ['serialization'],
  static : boost_static
)

boost_date_time_dep = dependency(
  boost_dependency_name,
  modules : ['date_time'],
  static : boost_static
)

boost_process_dep = dependency(
  boost_dependency_name,
  modules : ['process'],
  static : boost_static
)
#! >>> end boost deps
#! >>> end dependencies

#! ---
#! --- config.h generation
#! ---
config_h = configuration_data()
#! <<<

define_array = [
  ['PACKAGE', meson.project_name()],
  ['PACKAGE_NAME', meson.project_name()],
  ['PACKAGE_URL', 'https://netfab.frama.io/pages/glogik/'],
  ['PACKAGE_VERSION', meson.project_version()],
  ['VERSION', meson.project_version()],
  ['GK_LOGDIR', gk_logdir],
  ['GLOGIKD_USER', glogikd_user],
  ['GLOGIKD_GROUP', glogikd_group],
  ['DATA_DIR', gk_prefix / gk_datadir],
  ['DOC_DIR', gk_prefix / gk_docdir],
  ['PBM_DATA_DIR', gk_prefix / pbm_data_dir],
  ['QT_DATA_DIR', gk_prefix / qt_data_dir],
]

define_dep_array = [
  ['HAVE_BOOST_FILESYSTEM', boost_filesystem_dep.found()],
  ['HAVE_BOOST_THREAD', boost_thread_dep.found()],
  ['HAVE_BOOST_LOG_SETUP', boost_log_setup_dep.found()],
  ['HAVE_BOOST_LOG', boost_log_dep.found()],
  ['HAVE_BOOST_PROGRAM_OPTIONS', boost_program_options_dep.found()],
  ['HAVE_BOOST_SERIALIZATION', boost_serialization_dep.found()],
  ['HAVE_BOOST_DATE_TIME', boost_date_time_dep.found()],
  ['HAVE_BOOST_PROCESS', boost_process_dep.found()],
  ['DEBUGGING_ON', enable_debug],
  ['DEBUG_KEYS', enable_debug_keys],
  ['DEBUG_GKDBUS', enable_debug_gkdbus],
  ['DEBUG_LIBUSB_EXTRA', enable_debug_libusb],
  ['DEBUG_PBMFONT', enable_debug_pbmfont],
  ['DEBUG_LCD_PLUGINS', enable_debug_lcd_plugins],
]

foreach define: define_array
  config_h.set_quoted(define[0], define[1])
endforeach

foreach define: define_dep_array
  config_h.set10(define[0], define[1])
endforeach

config_h.set('SIZEOF_INT', int_size)
config_h.set10('HAVE_GKDBUS', dbus_dep.found())

config_h.set10('HAVE_SYSTRAY', enable_systray)
config_h.set10('HAVE_DESKTOP_NOTIFICATIONS', enable_notifications)
config_h.set10('HAVE_LIBNOTIFY', libnotify_dep.found())
config_h.set10('HAVE_GLIB_2_0', glib_dep.found())
config_h.set10('HAVE_QT', qt_dep.found())

#! TODO compile both, and chose implementation at runtime ?
if hidapi_dep.found()
  config_h.set10('HAVE_HIDAPI', hidapi_dep.found())
elif libusb_dep.found()
  config_h.set10('HAVE_LIBUSB', libusb_dep.found())
endif

foreach ident : [
  ['getpwnam',    '''#include <sys/types.h>
                     #include <pwd.h>'''],
  ['getgrnam',    '''#include <sys/types.h>
                     #include <grp.h>'''],
  ['initgroups',  '''#include <sys/types.h>
                     #include <grp.h>'''],
  ['setresgid',   '''#include <unistd.h>'''],
  ['setegid',     '''#include <unistd.h>'''],
  ['setregid',    '''#include <unistd.h>'''],
  ['setresuid',   '''#include <unistd.h>'''],
  ['seteuid',     '''#include <unistd.h>'''],
  ['setreuid',    '''#include <unistd.h>'''],
]
  have = cxx.has_function(ident[0], prefix: ident[1], args: '-D_GNU_SOURCE')
  if have
    config_h.set10('HAVE_' + ident[0].to_upper(), have)
  endif
endforeach

#! ----------
deps_versions_array = [
  #! libshared
  ['ICE', ice_dep],
  ['SM', sm_dep],
  #! daemon
  ['LIBHIDAPI', hidapi_dep],
  ['LIBUSB', libusb_dep],
  ['LIBUDEV', libudev_dep],
  ['DBUS', dbus_dep],
  #! service
  ['LIBNOTIFY', libnotify_dep],
  ['GLIB_2_0', glib_dep],
  ['LIBEVDEV', libevdev_dep],
  ['LIBX11', x11_dep],
  ['LIBXTST', xtst_dep],
  ['XORG_PROTO', xproto_dep],
  #! Qt gui
  ['QT', qt_dep],
]

foreach define : deps_versions_array
  dep_version = define[1].version()
  if dep_version != 'unknown'
    dep_symbol = 'GK_DEP_' + define[0] + '_VERSION_STRING'
    config_h.set_quoted(dep_symbol, dep_version)
  endif
endforeach

#! ----------
#! >>>

configure_file(
  output : 'config.h',
  configuration : config_h
)


#! ---
#! --- Building
#! ---
build_inc = include_directories('.')
inc = include_directories('src')

#! ---
#! --- GKUtils library
#! ---
#! <<<
gkutils_dir = 'src' / 'lib' / 'utils'
gkutils_sources = []

foreach filename : [
  'templates.hpp',
  'randomGenerator.cpp',
  'randomGenerator.hpp',
  'FSNotify.cpp',
  'FSNotify.hpp',
  'filesystem.cpp',
  'filesystem.hpp',
  'functions.cpp',
  'functions.hpp',
  'exception.cpp',
  'exception.hpp',
  'XDGUserDirs.cpp',
  'XDGUserDirs.hpp',
  'GKLogging.cpp',
  'GKLogging.hpp',
  'process.cpp',
  'process.hpp',
  'utils.hpp'
]
  gkutils_sources += gkutils_dir / filename
endforeach

gkutils_sources = files(gkutils_sources)

GKUtils_lib = library(
  'GKUtils',
  gkutils_sources,
  include_directories : [build_inc, inc],
  dependencies : [
    boost_dep,
    boost_thread_dep,
    boost_log_setup_dep,
    boost_log_dep,
    boost_filesystem_dep,
    boost_process_dep
  ],
  version : '0.0.0',
  soversion : '0',
  install : true,
)

GKUtils_lib_dep = declare_dependency(
  link_with : GKUtils_lib,
  dependencies : [ # FIXME
    boost_dep,
    boost_log_dep,
  ]
)
#! >>>

#! ---
#! --- GKShared library
#! ---
#! <<<
gkshared_dir = 'src' / 'lib' / 'shared'
gkshared_sources = []

foreach filename : [
  'deviceProperties.cpp',
  'deviceProperties.hpp',
  'deviceConfigurationFile.cpp',
  'deviceConfigurationFile.hpp',
  'GKeysBanksCapability.cpp',
  'GKeysBanksCapability.hpp',
  'GKeysMacro.cpp',
  'GKeysMacro.hpp',
  'glogik.cpp',
  'glogik.hpp',
]
  gkshared_sources += gkshared_dir / filename
endforeach

#! don't need sessionManager if dbus is disabled
if enable_dbus
  foreach filename : [
    'sessionManager.cpp',
    'sessionManager.hpp',
  ]
    gkshared_sources += gkshared_dir / filename
  endforeach
endif

gkshared_sources = files(gkshared_sources)

GKShared_lib = library(
  'GKShared',
  gkshared_sources,
  include_directories : [build_inc, inc],
  dependencies : [
    boost_dep,
    boost_serialization_dep,
    ice_dep,
    sm_dep,
    GKUtils_lib_dep,
  ],
  version : '0.0.0',
  soversion : '0',
  install : true,
)


GKShared_lib_dep = declare_dependency(
  link_with: GKShared_lib
)
#! >>>

#! ---
#! if dbus support is enabled, we must build :
#!  - GKDBus library
#!  - launcher binary
#!  - service binary
#!  - possibly Qt binary
if enable_dbus
  #! ---
  #! --- GKDBus library
  #! ---
  #! <<<
  gkdbus_dir = 'src' / 'lib' / 'dbus'
  gkdbus_sources = []

  foreach filename : [
    #! source files of GKDBus <<<
    'ArgTypes' / 'ArgBase.cpp',
    'ArgTypes' / 'ArgBase.hpp',
    'ArgTypes' / 'TypeBase.cpp',
    'ArgTypes' / 'TypeBase.hpp',
    'ArgTypes' / 'boolean.cpp',
    'ArgTypes' / 'boolean.hpp',
    'ArgTypes' / 'string.cpp',
    'ArgTypes' / 'string.hpp',
    'ArgTypes' / 'stringArray.cpp',
    'ArgTypes' / 'stringArray.hpp',
    'ArgTypes' / 'int32.cpp',
    'ArgTypes' / 'int32.hpp',
    'ArgTypes' / 'uint16.cpp',
    'ArgTypes' / 'uint16.hpp',
    'ArgTypes' / 'uint32.cpp',
    'ArgTypes' / 'uint32.hpp',
    'ArgTypes' / 'uint64.cpp',
    'ArgTypes' / 'uint64.hpp',
    'ArgTypes' / 'uint8.cpp',
    'ArgTypes' / 'uint8.hpp',
    'ArgTypes' / 'GKeysID.cpp',
    'ArgTypes' / 'GKeysID.hpp',
    'ArgTypes' / 'GKeysIDArray.cpp',
    'ArgTypes' / 'GKeysIDArray.hpp',
    'ArgTypes' / 'MKeysID.cpp',
    'ArgTypes' / 'MKeysID.hpp',
    'ArgTypes' / 'MKeysIDArray.cpp',
    'ArgTypes' / 'MKeysIDArray.hpp',
    'ArgTypes' / 'macro.cpp',
    'ArgTypes' / 'macro.hpp',
    'ArgTypes' / 'DevicesMap.cpp',
    'ArgTypes' / 'DevicesMap.hpp',
    'ArgTypes' / 'LCDPPArray.cpp',
    'ArgTypes' / 'LCDPPArray.hpp',
    'ArgTypes' / 'DepsMap.cpp',
    'ArgTypes' / 'DepsMap.hpp',
    'messages' / 'GKDBusMessage.cpp',
    'messages' / 'GKDBusMessage.hpp',
    'messages' / 'GKDBusReply.cpp',
    'messages' / 'GKDBusReply.hpp',
    'messages' / 'GKDBusErrorReply.cpp',
    'messages' / 'GKDBusErrorReply.hpp',
    'messages' / 'GKDBusRemoteMethodCall.cpp',
    'messages' / 'GKDBusRemoteMethodCall.hpp',
    'messages' / 'GKDBusBroadcastSignal.cpp',
    'messages' / 'GKDBusBroadcastSignal.hpp',
    'messages' / 'GKDBusAsyncContainer.cpp',
    'messages' / 'GKDBusAsyncContainer.hpp',
    'events' / 'callback.cpp',
    'events' / 'callback.hpp',
    'events' / 'callbackEvent.hpp',
    'events' / 'GKDBusEvent.cpp',
    'events' / 'GKDBusEvent.hpp',
    'events' / 'SIGas2v.cpp',
    'events' / 'SIGas2v.hpp',
    'events' / 'SIGb2v.cpp',
    'events' / 'SIGb2v.hpp',
    'events' / 'SIGq2v.cpp',
    'events' / 'SIGq2v.hpp',
    'events' / 'SIGs2as.cpp',
    'events' / 'SIGs2as.hpp',
    'events' / 'SIGs2b.cpp',
    'events' / 'SIGs2b.hpp',
    'events' / 'SIGs2D.cpp',
    'events' / 'SIGs2D.hpp',
    'events' / 'SIGs2s.cpp',
    'events' / 'SIGs2s.hpp',
    'events' / 'SIGs2v.cpp',
    'events' / 'SIGs2v.hpp',
    'events' / 'SIGsm2v.cpp',
    'events' / 'SIGsm2v.hpp',
    'events' / 'SIGsG2v.cpp',
    'events' / 'SIGsG2v.hpp',
    'events' / 'SIGsGM2v.cpp',
    'events' / 'SIGsGM2v.hpp',
    'events' / 'SIGss2aG.cpp',
    'events' / 'SIGss2aG.hpp',
    'events' / 'SIGss2am.cpp',
    'events' / 'SIGss2am.hpp',
    'events' / 'SIGss2aP.cpp',
    'events' / 'SIGss2aP.hpp',
    'events' / 'SIGss2b.cpp',
    'events' / 'SIGss2b.hpp',
    'events' / 'SIGss2s.cpp',
    'events' / 'SIGss2s.hpp',
    'events' / 'SIGss2v.cpp',
    'events' / 'SIGss2v.hpp',
    'events' / 'SIGssyt2b.cpp',
    'events' / 'SIGssyt2b.hpp',
    'events' / 'SIGssyyy2b.cpp',
    'events' / 'SIGssyyy2b.hpp',
    'events' / 'SIGv2v.cpp',
    'events' / 'SIGv2v.hpp',
    'GKDBusConnection.hpp',
    'GKDBus.cpp',
    'GKDBus.hpp',
    'GKDBusEvents.cpp',
    'GKDBusEvents.hpp',
  #! >>>
  ]
    gkdbus_sources += gkdbus_dir / filename
  endforeach

  GKDBus_lib = library(
    'GKDBus',
    gkdbus_sources,
    include_directories : [build_inc, inc],
    dependencies : [
      dbus_dep,
      GKUtils_lib_dep,
    ],
    version : '0.0.0',
    soversion : '0',
    install : true,
  )


  GKDBus_lib_dep = declare_dependency(
    link_with: GKDBus_lib,
    dependencies : [
      dbus_dep,
    ]
  )
  #! >>>

  #! ---
  #! --- Launcher binary
  #! ---
  #! <<<
  launcher_dir = 'src' / 'bin' / 'launcher'
  launcher_sources = []

  foreach filename : [
    'main.cpp',
    'DBusHandler.cpp',
    'DBusHandler.hpp',
    'launcher.cpp',
    'launcher.hpp',
  ]
    launcher_sources += launcher_dir / filename
  endforeach

  launcher_sources = files(launcher_sources)

  executable(
    'GKsLauncher',
    launcher_sources,
    include_directories : [build_inc, inc],
    dependencies : [
      thread_dep,
      boost_dep,
      boost_filesystem_dep,
      boost_program_options_dep,
      GKUtils_lib_dep,
      GKShared_lib_dep,
      GKDBus_lib_dep,
    ],
    install : true,
    install_rpath : gk_libdir_absolute
  )
  #! >>>

  #! ---
  #! --- Service binary
  #! ---
  #! <<<
  service_dir = 'src' / 'bin' / 'service'
  service_sources = []

  foreach filename : [
    'main.cpp',
    'devicesHandler.cpp',
    'devicesHandler.hpp',
    'GKeysEventManager.cpp',
    'GKeysEventManager.hpp',
    'initLog.cpp',
    'initLog.hpp',
    'DBusHandler.cpp',
    'DBusHandler.hpp',
    'service.cpp',
    'service.hpp',
    'virtualKeyboard.cpp',
    'virtualKeyboard.hpp',
  ]
    service_sources += service_dir / filename
  endforeach

  if enable_notifications
    foreach filename : [
      'desktopNotification.cpp',
      'desktopNotification.hpp',
    ]
      service_sources += service_dir / filename
    endforeach
  endif

  if enable_systray
    foreach filename : [
      'systray.cpp',
      'systray.hpp',
      'icons.cpp',
      'icons.hpp',
    ]
      service_sources += service_dir / filename
    endforeach
  endif

  service_sources = files(service_sources)
  if enable_systray
    service_sources += res_cpp
  endif

  executable(
    'GLogiKs',
    service_sources,
    include_directories : [build_inc, inc],
    dependencies : [
      qt_dep,
      thread_dep,
      boost_dep,
      boost_filesystem_dep,
      boost_program_options_dep,
      boost_serialization_dep,
      libevdev_dep,
      glib_dep,
      libnotify_dep,
      x11_dep,
      xtst_dep,
      GKUtils_lib_dep,
      GKShared_lib_dep,
      GKDBus_lib_dep,
    ],
    install : true,
    install_rpath : gk_libdir_absolute
  )
  #! >>>

  #! ---
  #! --- Qt gui binary
  #! ---
  if enable_qt6
  #! <<<
    gui_dir = 'src' / 'bin' / 'gui' / 'Qt'
    gui_sources = []

    foreach filename : [
      'AboutDialog' / 'AboutDialogTab.cpp',
      'AboutDialog' / 'AboutDialogTab.hpp',
      'AboutDialog' / 'AboutTab.cpp',
      'AboutDialog' / 'AboutTab.hpp',
      'AboutDialog' / 'DependenciesTab.cpp',
      'AboutDialog' / 'DependenciesTab.hpp',
      'AboutDialog' / 'LicenseTab.cpp',
      'AboutDialog' / 'LicenseTab.hpp',
      'AboutDialog' / 'AboutDialog.cpp',
      'AboutDialog' / 'AboutDialog.hpp',
      'Tab.cpp',
      'Tab.hpp',
      'DaemonAndServiceTab.cpp',
      'DaemonAndServiceTab.hpp',
      'DeviceControlTab.cpp',
      'DeviceControlTab.hpp',
      'BacklightColorTab.cpp',
      'BacklightColorTab.hpp',
      'LCDPluginsTab.cpp',
      'LCDPluginsTab.hpp',
      'GKeysTab.cpp',
      'GKeysTab.hpp',
      'mainWindow.cpp',
      'mainWindow.hpp',
      'main.cpp',
    ]
      gui_sources += gui_dir / filename
    endforeach

    gui_sources = files(gui_sources)

    executable(
      'GKcQt',
      gui_sources,
      include_directories : [build_inc, inc],
      dependencies : [
        qt_dep,
        boost_filesystem_dep,
        boost_program_options_dep,
        GKUtils_lib_dep,
        GKShared_lib_dep,
        GKDBus_lib_dep,
      ],
      install : true,
      install_rpath : gk_libdir_absolute
    )
    #! >>>
  endif #! if enable_qt6

endif #! if enable_dbus

#! ---
#! --- Daemon binary
#! ---
#! <<<
  daemon_dir = 'src' / 'bin' / 'daemon'
  daemon_sources = []

  foreach filename : [
    'main.cpp',
    'daemon.cpp',
    'daemon.hpp',
    'daemonStatus.hpp',
    'devicesManager.cpp',
    'devicesManager.hpp',
    'USB' / 'API' / 'detail.hpp',
    'USB' / 'API' / 'usbinit.cpp',
    'USB' / 'API' / 'usbinit.hpp',
    'USB' / 'Device' / 'detail.hpp',
    'USB' / 'Device' / 'USBDevice.cpp',
    'USB' / 'Device' / 'USBDevice.hpp',
    'USB' / 'Device' / 'USBDeviceID.cpp',
    'USB' / 'Device' / 'USBDeviceID.hpp',
    'USB' / 'Keyboard' / 'detail.hpp',
    'USB' / 'Keyboard' / 'KeyboardDriver.cpp',
    'USB' / 'Keyboard' / 'KeyboardDriver.hpp',
    'USB' / 'Keyboard' / 'USBKeyboardDriver.hpp',
    'Vendor' / 'Logitech' / 'G510' / 'detail.hpp',
    'Vendor' / 'Logitech' / 'G510' / 'G510.hpp',
    'Vendor' / 'Logitech' / 'G510' / 'G510Base.cpp',
    'Vendor' / 'Logitech' / 'G510' / 'G510Base.hpp',
  ]
    daemon_sources += daemon_dir / filename
  endforeach

  if hidapi_dep.found()
    daemon_sources += [
      daemon_dir / 'USB' / 'API' / 'hidapi.cpp',
      daemon_dir / 'USB' / 'API' / 'hidapi.hpp',
    ]
  elif libusb_dep.found()
    daemon_sources += [
      daemon_dir / 'USB' / 'API' / 'libusb.cpp',
      daemon_dir / 'USB' / 'API' / 'libusb.hpp',
    ]
  endif

  foreach filename : [
    'fontsManager.cpp',
    'fontsManager.hpp',
    'PixelsData.hpp',
    'pluginsManager.cpp',
    'pluginsManager.hpp',
    'Fonts' / 'fonts.hpp',
    'Fonts' / 'PBMFont.cpp',
    'Fonts' / 'PBMFont.hpp',
    'PBM' / 'PBM.hpp',
    'PBM' / 'PBMFile.cpp',
    'PBM' / 'PBMFile.hpp',
    'Plugins' / 'LCDPlugin.cpp',
    'Plugins' / 'LCDPlugin.hpp',
    'Plugins' / 'coretemp' / 'coretemp.cpp',
    'Plugins' / 'coretemp' / 'coretemp.hpp',
    'Plugins' / 'endscreen' / 'endscreen.cpp',
    'Plugins' / 'endscreen' / 'endscreen.hpp',
    'Plugins' / 'splashscreen' / 'splashscreen.cpp',
    'Plugins' / 'splashscreen' / 'splashscreen.hpp',
    'Plugins' / 'systemMonitor' / 'cpu-stats' / 'CPUData.cpp',
    'Plugins' / 'systemMonitor' / 'cpu-stats' / 'CPUData.h',
    'Plugins' / 'systemMonitor' / 'cpu-stats' / 'CPUSnapshot.cpp',
    'Plugins' / 'systemMonitor' / 'cpu-stats' / 'CPUSnapshot.h',
    'Plugins' / 'systemMonitor' / 'netsnap' / 'netSnapshots.cpp',
    'Plugins' / 'systemMonitor' / 'netsnap' / 'netSnapshots.hpp',
    'Plugins' / 'systemMonitor' / 'systemMonitor.cpp',
    'Plugins' / 'systemMonitor' / 'systemMonitor.hpp',
  ]
    daemon_sources += daemon_dir / 'LCD' / filename
  endforeach

  if enable_dbus
    foreach filename : [
      'Clients' / 'client.cpp',
      'Clients' / 'client.hpp',
      'Clients' / 'clientsManager.cpp',
      'Clients' / 'clientsManager.hpp',
      'Clients' / 'clientsSignals.cpp',
      'Clients' / 'clientsSignals.hpp',
      'sleepInhibition.cpp',
      'sleepInhibition.hpp',
    ]
      daemon_sources += daemon_dir / filename
    endforeach
  endif

  daemon_sources = files(daemon_sources)

  executable(
    'GLogiKd',
    daemon_sources,
    include_directories : [build_inc, inc],
    dependencies : [
      thread_dep,
      boost_dep,
      boost_filesystem_dep,
      boost_program_options_dep,
      libudev_dep,
      libusb_dep,
      hidapi_dep,
      GKUtils_lib_dep,
      GKShared_lib_dep,
      GKDBus_lib_dep,
    ],
    install : true,
    install_dir : gk_sbindir,
    install_rpath : gk_libdir_absolute
  )
#! >>>

#! ---
#! --- building and installing data files
#! ---
#! <<<
cdata = configuration_data()
#! used by data/dbus
cdata.set('GLOGIKD_USER', glogikd_user)
cdata.set('GLOGIKS_GROUP', glogiks_group)
#! used by data/init
cdata.set('INIT_NEED_DBUS', 'dbus')
#! used by data/udev
cdata.set('DEVICES_MODE', '0660')
cdata.set('GLOGIKD_GROUP', glogikd_group)
#! used by data/tmpfiles.d
cdata.set('GK_LOGDIR', gk_logdir)

#! TODO use configure_file build_subdir argument with meson >= 1.10
#! for subdir() commands marked by XXX
if enable_dbus
  subdir('data' / 'dbus') #! XXX
endif
subdir('data' / 'sysusers.d') #! XXX
subdir('data' / 'tmpfiles.d') #! XXX
subdir('data' / 'udev') #! XXX


if enable_dbus
  if enable_qt6
    install_data(
      'data' / 'applications' / 'GLogiK.desktop',
      install_dir : gk_datadir / 'applications'
    )

    install_subdir(
      'data' / 'gui' / 'qt' / 'qss',
      install_dir: qt_data_dir
    )
  endif

  if enable_notifications or enable_qt6
    install_subdir(
      'data' / 'icons' / 'hicolor',
      install_dir: gk_datadir / 'icons'
    )
  endif

  install_data(
    'data' / 'autostart' / 'GKsLauncher.desktop',
    install_dir : gk_sysconfdir / 'xdg' / 'autostart'
  )
endif

#! install documentation
install_data(
  ['NEWS.md', 'README.md'],
  rename : ['NEWS', 'README'],
  install_dir : gk_docdir)

install_data(
  ['AUTHORS', 'COPYING', 'VERSION'],
  install_dir : gk_docdir)

#! install openrc init file
configure_file(
  input : 'data' / 'init' / 'openrc' / 'glogikd.in',
  output : 'glogikd',
  install : true,
  install_dir : gk_sysconfdir / 'init.d',
  install_mode: 'rwxr-xr-x',
  configuration : cdata
)

#! install PBM files for daemon LCD plugins
foreach sub : ['coretemp', 'fonts', 'splashscreen', 'systemMonitor']
  install_subdir(
    'data' / 'pbm' / sub,
    install_dir : pbm_data_dir
  )
endforeach
#! >>>

#! ---
#! --- Summary
#! ---
summary(
  {
               'build type': get_option('buildtype'),
              'daemon user': glogikd_user,
             'daemon group': glogikd_group,
    'desktop service group': glogiks_group
  },
  section: 'Configuration',
)

summary(
  {
         'prefix': gk_prefix,
     'sysconfdir': gk_sysconfdir,
         'libdir': gk_libdir,
         'bindir': gk_bindir,
        'sbindir': gk_sbindir,
        'datadir': gk_datadir,
         'docdir': gk_docdir,
         'logdir': gk_logdir,
          'RPATH': gk_libdir_absolute,
   'udevrulesdir': udev_rules_dir
  },
  section: 'Paths'
)

summary(
  {
             'dbus': enable_dbus,
    'notifications': enable_notifications,
        'libnotify': enable_libnotify,
           'hidapi': enable_hidapi,
              'qt6': enable_qt6,
          'systray': enable_systray
  },
  section: 'Build options',
  bool_yn: true
)

summary(
  {
                'debug': enable_debug,
           'debug keys': enable_debug_keys,
         'debug GKDBus': enable_debug_gkdbus,
         'debug libusb': enable_debug_libusb,
      'debug PBM fonts': enable_debug_pbmfont,
    'debug LCD plugins': enable_debug_lcd_plugins
  },
  section: 'Debug options',
  bool_yn: true
)
