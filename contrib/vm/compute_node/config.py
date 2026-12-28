import config_default


# Global database running on Google Compute Engine with a static IP
db = "web"
db_config = {"uri": "http://130.211.113.153"}

requires_tos = False

pid_file = '/home/{server}/sagecell.pid'
max_kernels_per_cell_session = 5

config_default.provider_settings.update({
    "max_kernels": 80,
    "max_preforked": 10,
    })

config_default.provider_info.update({
    "launch": "ssh",
    "host": "localhost",
    "username": "{worker}",
    })
