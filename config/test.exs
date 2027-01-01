import Config

config :paste_bin,
  store: {PasteBin.FileStore, Path.join(System.tmp_dir!(), "paste_bin_test")},
  serve: false
