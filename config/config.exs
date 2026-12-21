import Config

config :paste_bin,
  port: 4000,
  store_dir: "priv/pastes",
  serve: true

import_config "#{config_env()}.exs"
