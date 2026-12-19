// nhl2k10 - ReXGlue Recompiled Project

#include <rex/app/title_app.h>
#include <rex/filesystem/file_system.h>

#include "generated/default/nhl2k10_init.h"

class Nhl2k10App : public rex::app::TitleApp {
 public:
  Nhl2k10App() : TitleApp("nhl2k10", GetRecompiledModule()) {}

 protected:
  // The game reads and writes its texture cache through "cache:\" without
  // mounting it first (on the console the cache partition is linked by the
  // dashboard), so link it to the SDK's cache partition mount.
  rex::Result<void> OnTitleLaunch(rex::kernel::TitleRuntime& title) override {
    auto& fs = title.GetFileSystem();
    if (!fs.FindLink("cache:")) {
      fs.Link("cache:", "\\Device\\Harddisk0\\Cache0");
    }
    return TitleApp::OnTitleLaunch(title);
  }
};

REX_TITLE_APP(Nhl2k10App)
