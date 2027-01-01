import Config

config :paste_bin,
  port: 4000,
  store: PasteBin.FileStore,
  store_dir: "priv/pastes",
  serve: true

import_config "#{config_env()}.exs"
