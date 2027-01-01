import Config

config :paste_bin,
  port: 4000,
  store: {PasteBin.FileStore, "priv/pastes"},
  serve: true

import_config "#{config_env()}.exs"
