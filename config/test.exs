import Config

config :paste_bin,
  store_dir: Path.join(System.tmp_dir!(), "paste_bin_test"),
  serve: false
