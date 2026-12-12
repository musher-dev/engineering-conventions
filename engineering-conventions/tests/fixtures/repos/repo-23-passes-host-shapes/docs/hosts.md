# Hosts

- Sign in at https://Console.Example.DEV, or read docs.example.dev.
- The staging API is api.staging.example.dev, under the *.staging.example.dev
  certificate; the mesh is mesh.dev.example.dev.
- Every app gets a host under *.apps.example.dev, such as my-app.apps.example.dev,
  my-app-a1b2c3.apps.example.dev, {name}.apps.example.dev, <name>.apps.example.dev
  or {name}-preview.apps.example.dev.
- Templates name a host by placeholder: %s.example.dev, %d.apps.example.dev,
  $APP.example.dev, ${APP}.apps.example.dev and {{ .Host }}.example.dev.
- In a regular expression, `\bconsole.example.dev`; in emphasis, _console.example.dev_.
- Write to team@example.dev; the bare domain is https://example.dev.
- Neither console.example.devops nor console.example.dev.example.com is under the domain.

Log in: https://auth.example.dev/login?redirect_uri=https%3A%2F%2Fapi.example.dev%2Fcallback
