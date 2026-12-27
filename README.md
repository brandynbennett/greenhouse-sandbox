# greenhouse-sandbox

A small paste service that exists to exercise [Greenhouse](https://github.com/brandynbennett/greenhouse) end to end. Its open issues labelled `greenhouse` are Greenhouse's test backlog, and some of them describe flaws that are in the code on purpose. Do not deploy it.

## API

- `POST /pastes` with `{"content": "..."}` returns `201` and `{"id": "..."}`.
- `GET /pastes/:id` returns the paste as plain text, or `404`.

The `201`, `200`, `404` and `422` responses send `X-Content-Type-Options: nosniff`, so browsers keep the declared content type.

## Develop

```shell
mix deps.get
mix test
mix run --no-halt   # serves on port 4000
```

CI runs `mix format --check-formatted`, `mix credo --strict` and `mix test`. The `ci` check is required on `main`.
