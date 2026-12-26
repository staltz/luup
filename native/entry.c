// The only C in Luup. A host finds a CLAP plugin through an exported struct named `clap_entry`,
// and Blood can export functions but not data. Everything it points to is Blood (src/plugin.blood).
#include <stdbool.h>
#include <stdint.h>

extern bool luup_entry_init(const char *plugin_path);
extern void luup_entry_deinit(void);
extern const void *luup_entry_get_factory(const char *factory_id);

__attribute__((visibility("default"))) const struct {
   uint32_t clap_version[3];
   bool (*init)(const char *);
   void (*deinit)(void);
   const void *(*get_factory)(const char *);
} clap_entry = {{1, 2, 11}, luup_entry_init, luup_entry_deinit, luup_entry_get_factory};

// Room for the tables that `luup_entry_init` fills in, since Blood has no global variables.
static uint64_t tables[64];
void *luup_tables(void) { return tables; }
