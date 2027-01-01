import Config

config :paste_bin,
  store: {PasteBin.EtsStore, :paste_bin_pastes},
  serve: false
