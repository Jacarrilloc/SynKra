# Resumen de U09: Front

- **Unidad:** U09 · Front (Blazor Server en `front/`, pruebas en `front.Tests/`, imagen y manifiesto).
- **Historia:** H-25 (dueña); contribuye a H-28 (imagen sin root) y H-26 (manifiesto).
- **Fecha:** 2026-11-28.
- **Sha de las corridas:** `ec6108e` (`git log -1 --format=%h -- front front.Tests deploy scripts`, salida literal en `evidencia/expone.txt`); cada archivo de `evidencia/` dice además el sha de la punta en que se tomó.
- **Máquina:** `x86_64` (`uname -m`, salida en `evidencia/expone.txt`), la del responsable del proyecto.
- **Esta tarea (U09-E) no tocó código:** ni `front/`, ni `front.Tests/`, ni `deploy/`, ni `scripts/`. Solo añadió este resumen, su evidencia y su bitácora.

## Qué expone

Archivos de `front/` (sin `wwwroot/`), tal como salen de `git ls-files`:

```
$ git ls-files front | grep -v '^front/wwwroot/'
front/.dockerignore
front/.gitignore
front/Api/ApiSynkra.Catalogo.cs
front/Api/ApiSynkra.Escrituras.cs
front/Api/ApiSynkra.cs
front/Api/CodigosFront.cs
front/Api/ConfiguracionApi.cs
front/Api/ErrorApiSynkraException.cs
front/Api/Modelos.cs
front/Api/ModelosCatalogo.cs
front/Api/ModelosDespliegue.cs
front/Components/App.razor
front/Components/Layout/MainLayout.razor
front/Components/Layout/NavMenu.razor
front/Components/Pages/Catalogo.razor
front/Components/Pages/Desplegar.razor
front/Components/Pages/Detalle.razor
front/Components/Pages/Reversion.razor
front/Components/Pages/SubirPlugin.razor
front/Components/Pages/VistaGeneral.razor
front/Components/Routes.razor
front/Components/_Imports.razor
front/Dockerfile
front/Program.cs
front/Synkra.Front.csproj
front/appsettings.json
```

Rutas de las pantallas:

```
$ grep -rhn '@page' front/Components/Pages
1:@page "/despliegues/{Id:long}"
2:@page "/paises/{Pais}"
1:@page "/despliegues/{Id:long}/volver"
1:@page "/catalogo/{Core}/subir"
1:@page "/"
1:@page "/desplegar"
1:@page "/catalogo"
```

Métodos públicos de `ApiSynkra`, por archivo `partial` (`ApiSynkra.cs`: vista general, historial y despliegue; `ApiSynkra.Catalogo.cs`: cores y plugins; `ApiSynkra.Escrituras.cs`: verificar, crear plan, confirmar, revertir y subir):

```
$ grep -n 'public Task' front/Api/ApiSynkra*.cs
front/Api/ApiSynkra.Catalogo.cs:5:    public Task<IReadOnlyList<CoreRegistrado>> CoresAsync(CancellationToken ct = default)
front/Api/ApiSynkra.Catalogo.cs:8:    public Task<IReadOnlyList<PluginRegistrado>> PluginsAsync(string core, CancellationToken ct = default)
front/Api/ApiSynkra.Catalogo.cs:11:    public Task<IReadOnlyList<PluginRegistrado>> PluginsConEtiquetaAsync(string core, string clave, string valor, CancellationToken ct = default)
front/Api/ApiSynkra.cs:25:    public Task<IReadOnlyList<VistaPais>> VistaGeneralAsync(CancellationToken ct = default)
front/Api/ApiSynkra.cs:28:    public Task<IReadOnlyList<ResumenDespliegue>> HistorialAsync(string pais, CancellationToken ct = default)
front/Api/ApiSynkra.cs:31:    public Task<Despliegue> DespliegueAsync(long id, CancellationToken ct = default)
front/Api/ApiSynkra.Escrituras.cs:11:    public Task<Veredicto> VerificarAsync(SeleccionVerificacion seleccion, CancellationToken ct = default)
front/Api/ApiSynkra.Escrituras.cs:14:    public Task<PlanDespliegue> CrearPlanAsync(SolicitudPlan solicitud, string? usuario, CancellationToken ct = default)
front/Api/ApiSynkra.Escrituras.cs:17:    public Task<Confirmacion> ConfirmarAsync(long planId, string? usuario, CancellationToken ct = default)
front/Api/ApiSynkra.Escrituras.cs:20:    public Task<PlanDespliegue> RevertirAsync(long origenId, string? usuario, CancellationToken ct = default)
front/Api/ApiSynkra.Escrituras.cs:23:    public Task<PluginRegistrado> SubirPluginAsync(string core, Stream jar, string nombreArchivo, string? etiquetas, CancellationToken ct = default)
```

La imagen (`docker image inspect localhost:5001/synkra-front:0.1.0`): etiqueta, usuario numérico, puerto y `Entrypoint`:

```
$ docker image inspect localhost:5001/synkra-front:0.1.0
RepoTags=[localhost:5001/synkra-front:0.1.0]
User=10001:10001
ExposedPorts=map[8080/tcp:{}]
Entrypoint=[dotnet Synkra.Front.dll]
```

Los objetos del manifiesto que son del front (`kubectl kustomize deploy/overlays/kind`, solo `synkra-front`: `kind`, `namespace`, `name`):

```
$ kubectl kustomize deploy/overlays/kind
Service synkra synkra-front
Deployment synkra synkra-front
Ingress synkra synkra-front
```

Pantalla del PRD §9.4, página y clase de prueba (cada clase existe como archivo en `front.Tests`; salida de `ls front.Tests` en `evidencia/expone.txt`):

| Pantalla del PRD §9.4 | Página | Clase de prueba |
|---|---|---|
| Vista general | `/` (`VistaGeneral.razor`) | `VistaGeneralTest` |
| Catálogo y subida | `/catalogo` (`Catalogo.razor`) y `/catalogo/{Core}/subir` (`SubirPlugin.razor`) | `CatalogoTest`, `ApiSynkraCatalogoTest`, `SubidaCatalogoTest` |
| Desplegar | `/desplegar` (`Desplegar.razor`) | `DesplegarTest` |
| Detalle y vuelta atrás | `/despliegues/{Id}`, `/paises/{Pais}` (`Detalle.razor`) y `/despliegues/{Id}/volver` (`Reversion.razor`) | `DetalleTest`, `ReversionDetalleTest` |

Transversales: `ApiSynkraTest` y `ApiSynkraEscriturasTest` (el cliente), `MenuTest` y `ArranqueTest` (el menú y el arranque de la aplicación como proceso aparte).

## Cómo se prueba

- **bUnit con el `ApiSynkra` real sobre `ManejadorHttpSimulado`:** las pruebas de las pantallas montan los componentes con el cliente verdadero, cuyo `HttpMessageHandler` es un simulado (sin servidor ni puertos); los fixtures son JSON con los campos de la API.
- **Filtros del plan por contenido del nombre** (`dotnet test --filter <texto>`): `CatalogoTest` toma también `ApiSynkraCatalogoTest` y `SubidaCatalogoTest`; `DetalleTest` toma `ReversionDetalleTest`.
- **La prueba de arranque** (`ArranqueTest`) levanta la aplicación como proceso aparte.
- **Todo `dotnet` corre en `mcr.microsoft.com/dotnet/sdk:10.0.404`** por `scripts/dotnet-docker.sh` (la imagen se descargó una vez en U09-A; esta tarea no descargó nada).
- **Las mutaciones se hacen en copias**, nunca sobre la rama (cada revisión las corrió así).
- **La imagen y el manifiesto** se verifican con los verificadores de U09-D: `scripts/verificar-front.py` (el overlay) y `scripts/verificar-imagenes.sh` (las cuatro imágenes).

## Recorrido de la demo

Recorrido de CU2, CU4 y CU5 en `https://synkra.local`, país `pe`, hecho por el responsable del proyecto en su navegador; el orquestador corrió `bash bitacoras/U09-E-evidencia/paso.sh <n> <nombre>` tras cada paso, desde el worktree (solo lee). `synkra.local` se resolvió con una línea en `/etc/hosts` puesta por el responsable, y el certificado se aceptó como excepción del navegador; el navegador integrado del orquestador rechazó el certificado autofirmado, así que el recorrido no se hizo con él (`bitacoras/U09-E.md`, fase 2). Los despliegues fueron D1 = #6, D2 = #7 y D3 = #8. `VC` es `2.1.0`, leída de `core/build.gradle.kts` (línea `VC=` de `paso-00-inicio.txt`).

Cada subsección dice qué se hizo, lo que la pantalla mostró según el responsable (de `bitacoras/U09-E.md`, fase 2), las llamadas que se esperaban en el log del front, y pega **tal cual** lo que salió del paso (`paso-<n>-<nombre>.txt`, desde su sección de llamadas): la lista `MÉTODO ruta código` y la lectura de vuelta de la API y de `kubectl`. Las rutas con consulta salen redactadas (`?*`) en el log de .NET 10; no se cambió la configuración de logs. El front llama dos veces a algunas lecturas al abrir una página (el prerender y el circuito interactivo de Blazor Server); no se cuenta como fallo.

### Paso 0: inicio

- **Qué se hizo:** Corre la preparación (fase 1): clúster nuevo con `make install`, catálogo con `scripts/e2e-api.sh`, punto de partida de `pe`.
- **Lo que mostró la pantalla:** Sin pantalla.
- **Llamadas esperadas en el log del front:** ninguna
- **Resultado frente a lo esperado:** `pe` vacío: lectura `vacio`, sin despliegues, sin Deployment en `synkra-pe`.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-00-inicio.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/paises 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"vacio","concuerda":true,"ultimoDespliegueId":null}]

[]

imagen: no hay
pods:
no hay pods
resourceVersion Deployment/synkra-core
no hay
resourceVersion ConfigMap/synkra-core-config
no hay
```

### Paso 1: vista

- **Qué se hizo:** Abrir `/` (Vista general).
- **Lo que mostró la pantalla:** `co` Leído y Sí; `pe` Vacío (responsable).
- **Llamadas esperadas en el log del front:** `GET /api/paises`
- **Resultado frente a lo esperado:** La lectura de vuelta coincide con lo visto. El archivo trae más lecturas que la esperada (`/api/cores` y `/api/cores/synkra-core/plugins`): el log cuenta desde el paso 0 y el registro no dice qué páginas se abrieron antes de correr `paso.sh 01`.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-01-vista.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/paises 200
GET /api/paises 200
GET /api/paises 200
GET /api/cores 200
GET /api/cores/synkra-core/plugins 200
GET /api/paises 200
GET /api/cores 200
GET /api/cores 200
GET /api/cores/synkra-core/plugins 200
GET /api/paises 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"vacio","concuerda":true,"ultimoDespliegueId":null}]

[]

imagen: no hay
pods:
no hay pods
resourceVersion Deployment/synkra-core
no hay
resourceVersion ConfigMap/synkra-core-config
no hay
```

### Paso 2: catalogo

- **Qué se hizo:** Abrir «Catálogo» (solo se mira).
- **Lo que mostró la pantalla:** El catálogo (responsable, sin más detalle).
- **Llamadas esperadas en el log del front:** `GET /api/cores`, un `GET /api/cores/<core>/plugins` por core
- **Resultado frente a lo esperado:** Coincide: `GET /api/cores` y `GET /api/cores/synkra-core/plugins`. Lo que mostraba la pantalla (versiones y plugins) no está en el archivo del paso.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-02-catalogo.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/cores 200
GET /api/cores/synkra-core/plugins 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"vacio","concuerda":true,"ultimoDespliegueId":null}]

[]

imagen: no hay
pods:
no hay pods
resourceVersion Deployment/synkra-core
no hay
resourceVersion ConfigMap/synkra-core-config
no hay
```

### Paso 3: cu2-verifica

- **Qué se hizo:** «Desplegar»: `pe`, `synkra-core`, `VC`, filtro `pais=pe`, marcar `kyc-pe 1.3.0`.
- **Lo que mostró la pantalla:** Sin descripción de la pantalla: el responsable pulsó «Preparar plan» antes de confirmar el veredicto en pantalla («no vi lo de aprobada»).
- **Llamadas esperadas en el log del front:** `GET /api/cores/synkra-core/plugins?pais=pe`, `POST /api/verificaciones` (una por cambio)
- **Resultado frente a lo esperado:** Coincide: la lectura filtrada (`?*`) y dos `POST /api/verificaciones` `200`. **Desviación:** el archivo ya trae `POST /api/despliegues` `201` (el plan de D1), que el guion ponía en el paso 4.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-03-cu2-verifica.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/paises 200
GET /api/cores 200
GET /api/cores/synkra-core/plugins 200
GET /api/paises 200
GET /api/cores 200
GET /api/cores/synkra-core/plugins 200
POST /api/verificaciones 200
GET /api/cores/synkra-core/plugins?* 200
POST /api/verificaciones 200
POST /api/despliegues 201

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"vacio","concuerda":true,"ultimoDespliegueId":null}]

[]

imagen: no hay
pods:
no hay pods
resourceVersion Deployment/synkra-core
no hay
resourceVersion ConfigMap/synkra-core-config
no hay
```

### Paso 4: cu2-plan

- **Qué se hizo:** Usuario y «Preparar plan».
- **Lo que mostró la pantalla:** Ya hecho al final del paso 3; el paso 4 se corrió segundos después.
- **Llamadas esperadas en el log del front:** `POST /api/despliegues` `201`
- **Resultado frente a lo esperado:** **Desviación:** `(ninguna)`: el `POST` quedó en el archivo del paso 3. D1 (#6) quedó con `creadoPor` `anonimo`: el campo «Usuario» no tenía `ana` al preparar.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-04-cu2-plan.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
(ninguna)

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"vacio","concuerda":true,"ultimoDespliegueId":null}]

[]

imagen: no hay
pods:
no hay pods
resourceVersion Deployment/synkra-core
no hay
resourceVersion ConfigMap/synkra-core-config
no hay
```

### Paso 5: cu2-confirma

- **Qué se hizo:** Usuario `luis` y «Confirmar».
- **Lo que mostró la pantalla:** #6 Aplicando, creado por `anonimo`, confirmado por `luis` (responsable).
- **Llamadas esperadas en el log del front:** `POST /api/despliegues/<D1>/confirmacion` `202`
- **Resultado frente a lo esperado:** Coincide: `POST /api/despliegues/6/confirmacion 202`, seguido de las lecturas del detalle.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-05-cu2-confirma.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
POST /api/despliegues/6/confirmacion 202
GET /api/despliegues/6 200
GET /api/paises/pe/despliegues 200
GET /api/despliegues/6 200
GET /api/paises/pe/despliegues 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"leido","concuerda":true,"ultimoDespliegueId":6}]

[{"id":6,"tipo":"despliegue","origenId":null,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"anonimo","confirmadoPor":"luis"}]

imagen: localhost:5001/synkra-core-ejemplo:2.1.0@sha256:a7b22c290bff6eed482303efc0efdb6448063ebb317805301e9f48835b182e76 localhost:5001/synkra-init-descarga:1.0.0
pods:
NAME                           READY   STATUS    RESTARTS   AGE   IP            NODE            NOMINATED NODE   READINESS GATES
synkra-core-8486bc48d4-qhzgq   1/1     Running   0          54s   10.244.1.10   synkra-worker   <none>           <none>
resourceVersion Deployment/synkra-core
11973
resourceVersion ConfigMap/synkra-core-config
11915
```

### Paso 6: cu2-listo

- **Qué se hizo:** Detalle de D1 y «Actualizar» hasta `Listo`; «Vista general».
- **Lo que mostró la pantalla:** «Vista general» con `pe` Leído, Sí y #6 (captura del responsable).
- **Llamadas esperadas en el log del front:** `GET /api/despliegues/<D1>`, `GET /api/paises/pe/despliegues`
- **Resultado frente a lo esperado:** Coincide: `pe` `leido`, `concuerda` `true`, `ultimoDespliegueId` 6; D1 `listo`, `kyc-pe 1.3.0`, `creadoPor` `anonimo`, `confirmadoPor` `luis`; el Deployment `synkra-core` corre la imagen por digest.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-06-cu2-listo.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/despliegues/6 200
GET /api/paises/pe/despliegues 200
GET /api/paises 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"leido","concuerda":true,"ultimoDespliegueId":6}]

[{"id":6,"tipo":"despliegue","origenId":null,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"anonimo","confirmadoPor":"luis"}]

imagen: localhost:5001/synkra-core-ejemplo:2.1.0@sha256:a7b22c290bff6eed482303efc0efdb6448063ebb317805301e9f48835b182e76 localhost:5001/synkra-init-descarga:1.0.0
pods:
NAME                           READY   STATUS    RESTARTS   AGE     IP            NODE            NOMINATED NODE   READINESS GATES
synkra-core-8486bc48d4-qhzgq   1/1     Running   0          2m27s   10.244.1.10   synkra-worker   <none>           <none>
resourceVersion Deployment/synkra-core
11973
resourceVersion ConfigMap/synkra-core-config
11915
```

### Paso 7: cu4-rechazo

- **Qué se hizo:** «Desplegar» recargado: `pe`, `synkra-core`, `VC`, marcar `kyc-pe 2.0.0`.
- **Lo que mostró la pantalla:** El rechazo, sin pulsar nada más (responsable).
- **Llamadas esperadas en el log del front:** `POST /api/verificaciones` `200`, **ningún** `POST /api/despliegues`
- **Resultado frente a lo esperado:** Coincide: dos `POST /api/verificaciones` `200` y ningún `POST /api/despliegues`. CU4: nada llegó a `pe`; los dos `resourceVersion` y el historial son los del paso 6.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-07-cu4-rechazo.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/paises 200
GET /api/cores 200
GET /api/cores/synkra-core/plugins 200
POST /api/verificaciones 200
POST /api/verificaciones 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"leido","concuerda":true,"ultimoDespliegueId":6}]

[{"id":6,"tipo":"despliegue","origenId":null,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"anonimo","confirmadoPor":"luis"}]

imagen: localhost:5001/synkra-core-ejemplo:2.1.0@sha256:a7b22c290bff6eed482303efc0efdb6448063ebb317805301e9f48835b182e76 localhost:5001/synkra-init-descarga:1.0.0
pods:
NAME                           READY   STATUS    RESTARTS   AGE     IP            NODE            NOMINATED NODE   READINESS GATES
synkra-core-8486bc48d4-qhzgq   1/1     Running   0          3m26s   10.244.1.10   synkra-worker   <none>           <none>
resourceVersion Deployment/synkra-core
11973
resourceVersion ConfigMap/synkra-core-config
11915
```

### Paso 8: cu5-fallo

- **Qué se hizo:** «Desplegar»: `pe`, `synkra-core`, `3.0.0`, `kyc-pe 2.0.0`; preparar (`ana`) y confirmar (`luis`).
- **Lo que mostró la pantalla:** #7 Aplicando, versión 3.0.0, `ana` y `luis` (responsable).
- **Llamadas esperadas en el log del front:** `POST /api/verificaciones`, `POST /api/despliegues` `201`, `POST …/<D2>/confirmacion` `202`
- **Resultado frente a lo esperado:** Coincide: `POST /api/despliegues 201` y `POST /api/despliegues/7/confirmacion 202`.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-08-cu5-fallo.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/paises 200
GET /api/cores 200
GET /api/paises 200
GET /api/cores 200
GET /api/cores/synkra-core/plugins 200
POST /api/verificaciones 200
POST /api/verificaciones 200
POST /api/despliegues 201
POST /api/despliegues/7/confirmacion 202
GET /api/despliegues/7 200
GET /api/paises/pe/despliegues 200
GET /api/despliegues/7 200
GET /api/paises/pe/despliegues 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"leido","concuerda":false,"ultimoDespliegueId":6}]

[{"id":7,"tipo":"despliegue","origenId":null,"estado":"aplicando","versionCore":"3.0.0","plugins":["kyc-pe 2.0.0"],"creadoPor":"ana","confirmadoPor":"luis"},{"id":6,"tipo":"despliegue","origenId":null,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"anonimo","confirmadoPor":"luis"}]

imagen: localhost:5001/synkra-core-ejemplo:2.1.0@sha256:a7b22c290bff6eed482303efc0efdb6448063ebb317805301e9f48835b182e76 localhost:5001/synkra-init-descarga:1.0.0
pods:
NAME                           READY   STATUS    RESTARTS      AGE     IP            NODE            NOMINATED NODE   READINESS GATES
synkra-core-55597859bd-spb7v   0/1     Error     2 (23s ago)   42s     10.244.1.11   synkra-worker   <none>           <none>
synkra-core-8486bc48d4-qhzgq   1/1     Running   0             5m12s   10.244.1.10   synkra-worker   <none>           <none>
resourceVersion Deployment/synkra-core
12406
resourceVersion ConfigMap/synkra-core-config
12393
```

### Paso 9: cu5-fallido

- **Qué se hizo:** Detalle de D2 y «Actualizar» hasta `Fallido`; «Vista general».
- **Lo que mostró la pantalla:** #7 Fallido a las 12:54:32 UTC; el contexto dice «Venció el plazo de vigilancia…» (responsable; es C-143).
- **Llamadas esperadas en el log del front:** `GET /api/despliegues/<D2>`, `GET /api/paises/pe/despliegues`
- **Resultado frente a lo esperado:** Coincide: D2 `fallido`, `pe` `concuerda` `false` y último despliegue 6. El archivo no trae el contexto; la lectura posterior de la API (`evidencia/contexto-d2.txt`) muestra en `logCore` el `ERROR … VERSION_INCOMPATIBLE plugin=kyc-pe …` y en `eventos` «Venció el plazo de vigilancia sin que el despliegue quedara listo».
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-09-cu5-fallido.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/despliegues/7 200
GET /api/paises/pe/despliegues 200
GET /api/paises 200
GET /api/despliegues/7 200
GET /api/paises/pe/despliegues 200
GET /api/despliegues/7 200
GET /api/paises/pe/despliegues 200
GET /api/despliegues/7 200
GET /api/paises/pe/despliegues 200
GET /api/paises 200
GET /api/paises 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"leido","concuerda":false,"ultimoDespliegueId":6}]

[{"id":7,"tipo":"despliegue","origenId":null,"estado":"fallido","versionCore":"3.0.0","plugins":["kyc-pe 2.0.0"],"creadoPor":"ana","confirmadoPor":"luis"},{"id":6,"tipo":"despliegue","origenId":null,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"anonimo","confirmadoPor":"luis"}]

imagen: localhost:5001/synkra-init-descarga:1.0.0 localhost:5001/synkra-core-ejemplo:2.1.0@sha256:a7b22c290bff6eed482303efc0efdb6448063ebb317805301e9f48835b182e76
pods:
NAME                           READY   STATUS             RESTARTS      AGE     IP            NODE            NOMINATED NODE   READINESS GATES
synkra-core-55597859bd-spb7v   0/1     CrashLoopBackOff   5 (85s ago)   5m18s   10.244.1.11   synkra-worker   <none>           <none>
synkra-core-8486bc48d4-qhzgq   1/1     Running            0             9m48s   10.244.1.10   synkra-worker   <none>           <none>
resourceVersion Deployment/synkra-core
12406
resourceVersion ConfigMap/synkra-core-config
12393
```

### Paso 10: cu5-vuelta

- **Qué se hizo:** Historial de `pe`, «Volver a este» en D1; `ana` prepara la vuelta y `luis` la confirma.
- **Lo que mostró la pantalla:** #8 Reversión de #6, Listo a los 3 s (responsable).
- **Llamadas esperadas en el log del front:** `GET /api/despliegues/<D1>`, `POST /api/despliegues/<D1>/reversion` `201`, `POST …/<D3>/confirmacion` `202`
- **Resultado frente a lo esperado:** Coincide: `GET /api/despliegues/6`, `POST /api/despliegues/6/reversion 201` y `POST /api/despliegues/8/confirmacion 202`.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-10-cu5-vuelta.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/paises/pe/despliegues 200
GET /api/despliegues/6 200
POST /api/despliegues/6/reversion 201
POST /api/despliegues/8/confirmacion 202
GET /api/despliegues/8 200
GET /api/paises/pe/despliegues 200
GET /api/despliegues/8 200
GET /api/paises/pe/despliegues 200
GET /api/despliegues/8 200
GET /api/paises/pe/despliegues 200
GET /api/despliegues/8 200
GET /api/paises/pe/despliegues 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"leido","concuerda":true,"ultimoDespliegueId":8}]

[{"id":8,"tipo":"reversion","origenId":6,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"ana","confirmadoPor":"luis"},{"id":7,"tipo":"despliegue","origenId":null,"estado":"fallido","versionCore":"3.0.0","plugins":["kyc-pe 2.0.0"],"creadoPor":"ana","confirmadoPor":"luis"},{"id":6,"tipo":"despliegue","origenId":null,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"anonimo","confirmadoPor":"luis"}]

imagen: localhost:5001/synkra-core-ejemplo:2.1.0@sha256:a7b22c290bff6eed482303efc0efdb6448063ebb317805301e9f48835b182e76 localhost:5001/synkra-init-descarga:1.0.0
pods:
NAME                           READY   STATUS    RESTARTS   AGE   IP            NODE            NOMINATED NODE   READINESS GATES
synkra-core-8486bc48d4-qhzgq   1/1     Running   0          11m   10.244.1.10   synkra-worker   <none>           <none>
resourceVersion Deployment/synkra-core
13119
resourceVersion ConfigMap/synkra-core-config
13101
```

### Paso 11: cu5-listo

- **Qué se hizo:** Detalle de D3, «Actualizar» hasta `Listo`; «Vista general».
- **Lo que mostró la pantalla:** Historial: #8 reversión listo, #7 despliegue fallido, #6 despliegue listo; `pe` concuerda Sí (responsable).
- **Llamadas esperadas en el log del front:** `GET /api/despliegues/<D3>`, `GET /api/paises/pe/despliegues`, `GET /api/paises`
- **Resultado frente a lo esperado:** Coincide: historial `reversion` `listo` (origen 6), `despliegue` `fallido`, `despliegue` `listo`; `pe` `concuerda` `true`, último despliegue 8.
- **Archivo:** `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-11-cu5-listo.txt`

Pegado: las llamadas, la lectura de `GET /api/paises`, la de `GET /api/paises/pe/despliegues` y lo de `kubectl` de `synkra-pe` (imagen, pods y los dos `resourceVersion`), en ese orden; se omiten solo los renglones de encabezado `## ...`.

```
GET /api/despliegues/8 200
GET /api/paises/pe/despliegues 200
GET /api/despliegues/8 200
GET /api/paises/pe/despliegues 200
GET /api/paises 200
GET /api/paises/pe/despliegues 200

[{"pais":"co","lectura":"leido","concuerda":true,"ultimoDespliegueId":5},{"pais":"pe","lectura":"leido","concuerda":true,"ultimoDespliegueId":8}]

[{"id":8,"tipo":"reversion","origenId":6,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"ana","confirmadoPor":"luis"},{"id":7,"tipo":"despliegue","origenId":null,"estado":"fallido","versionCore":"3.0.0","plugins":["kyc-pe 2.0.0"],"creadoPor":"ana","confirmadoPor":"luis"},{"id":6,"tipo":"despliegue","origenId":null,"estado":"listo","versionCore":"2.1.0","plugins":["kyc-pe 1.3.0"],"creadoPor":"anonimo","confirmadoPor":"luis"}]

imagen: localhost:5001/synkra-core-ejemplo:2.1.0@sha256:a7b22c290bff6eed482303efc0efdb6448063ebb317805301e9f48835b182e76 localhost:5001/synkra-init-descarga:1.0.0
pods:
NAME                           READY   STATUS    RESTARTS   AGE   IP            NODE            NOMINATED NODE   READINESS GATES
synkra-core-8486bc48d4-qhzgq   1/1     Running   0          12m   10.244.1.10   synkra-worker   <none>           <none>
resourceVersion Deployment/synkra-core
13119
resourceVersion ConfigMap/synkra-core-config
13101
```

### Comprobaciones entre pasos

1. **CU4: nada llegó al clúster (pasos 6 y 7).** Cumple. La imagen, los dos `resourceVersion` (`Deployment/synkra-core` 11973 y `ConfigMap/synkra-core-config` 11915) y el historial de `pe` (un solo despliegue, D1) son los mismos en `paso-06-cu2-listo.txt` y `paso-07-cu4-rechazo.txt`; el paso 7 no tiene ningún `POST /api/despliegues` (`bitacoras/U09-E-evidencia/ca2.txt`).
2. **El usuario de cada `POST` (pasos 3 a 11).** Cumple en parte. El log del front no registra el encabezado; lo dice el registro de la API: `creadoPor` `ana` y `confirmadoPor` `luis` en D2 (#7) y D3 (#8); en **D1 (#6)** `creadoPor` es `anonimo` y `confirmadoPor` `luis` (`paso-06-cu2-listo.txt`, `paso-11-cu5-listo.txt`). Desviación del recorrido, no de la aplicación: el campo «Usuario» estaba vacío al preparar D1.
3. **`concuerda`.** Cumple. `false` en `paso-09-cu5-fallido.txt` (el clúster corre lo de D1 y el último despliegue listo es el 6) y `true` en `paso-11-cu5-listo.txt` (último despliegue 8).
4. **Las confirmaciones y la reversión.** Cumple. Tres `POST …/confirmacion` `202` (D1, D2 y la reversión D3) y un `POST …/reversion` `201`, con las cuatro líneas en `bitacoras/U09-E-evidencia/ca2.txt`.
5. **Doce archivos y ninguna `FALLA`.** Cumple (`ca2.txt`: `fallas=1` es el código de `grep` sin coincidencias).
6. **La tupla final de CA-2.** **No cumple tal cual:** el historial de `pe` en el paso 11 es `reversion listo ana luis`, `despliegue fallido ana luis` y `despliegue listo anonimo luis` (`ca2.txt`); la tarea esperaba `ana` también en el tercero. La causa es la desviación 14 de abajo.
7. **Lecturas repetidas.** Varias lecturas aparecen dos veces seguidas en los archivos (prerender y circuito interactivo); no se cuentan como fallo.

## Salidas reales

Corridas frescas sobre la punta de la rama (cada archivo de `evidencia/` lleva fecha, sha, comando y salida completos; su sha es el de la punta justo antes de su propio commit). Ningún código cambió desde el sha de la cabecera.

**Suite completa** (`evidencia/pruebas.txt`):

```
$ scripts/dotnet-docker.sh test front.Tests --logger "trx;LogFileName=todo.trx" --results-directory front.Tests/TestResults; echo "salida=$?"
Passed!  - Failed:     0, Passed:   117, Skipped:     0, Total:   117, Duration: 1 s - Synkra.Front.Tests.dll (net10.0)
salida=0
$ python3 -I bitacoras/U09-A-evidencia/trx.py front.Tests/TestResults/todo.trx
total=117 executed=117 passed=117 failed=0 notExecuted=0
$ python3 -I bitacoras/U09-E-evidencia/conteo.py front.Tests/TestResults/todo.trx
   8 ApiSynkraCatalogoTest
  16 ApiSynkraEscriturasTest
  19 ApiSynkraTest
   2 ArranqueTest
  10 CatalogoTest
  21 DesplegarTest
  14 DetalleTest
   1 MenuTest
   7 ReversionDetalleTest
   7 SubidaCatalogoTest
  12 VistaGeneralTest
 117 total
```

Los tres filtros del plan y el `grep` de U09-T06 corrido después de compilar (`evidencia/filtros.txt`):

```
Passed!  - Failed:     0, Passed:    25, Skipped:     0, Total:    25, Duration: 379 ms - Synkra.Front.Tests.dll (net10.0)
Passed!  - Failed:     0, Passed:    21, Skipped:     0, Total:    21, Duration: 1 s - Synkra.Front.Tests.dll (net10.0)
Passed!  - Failed:     0, Passed:    21, Skipped:     0, Total:    21, Duration: 431 ms - Synkra.Front.Tests.dll (net10.0)
resto=1
```

Verificadores (`evidencia/verificadores.txt`):

```
$ kubectl kustomize deploy/overlays/kind | python3 -I scripts/verificar-front.py
OK front: 3 objetos
$ bash scripts/verificar-imagenes.sh
OK versiones: backend 0.1.0, init 1.0.0, front 0.1.0
OK imagenes
salida=0
```

Frente a la corrida de U09-D (CA-1 de U09-D, `bitacoras/U09-D.md`): los totales coinciden (117 en la suite; 25, 21 y 21 en los filtros). La tarea de U09-D traía 24, 17 y 21 y 112 y se enmendó después; las cifras de las revisiones de cada tarea se citan en «Cifras y su fuente» y **no** son las de hoy. El `grep` de U09-T06 da `resto=1`, lo esperado tras la enmienda de U09-D.

## Desviaciones del diseño

Cada una dice qué decía el plan o el diseño, qué se hizo, quién la anotó y si el revisor la aceptó.

1. **.NET 10 en vez de .NET 8.** El plan dice .NET 8; .NET 8 salió de soporte el 2026-11-10. Anotada en `bitacoras/U09-A.md` (desviación 1); aceptada en `revisiones/U09-A/ronda-1.md` («Aceptada»).
2. **`HttpMessageHandler` simulado en vez de un servidor HTTP con puerto.** U09-T01 habla de un servidor simulado; se usó `ManejadorHttpSimulado`. `bitacoras/U09-A.md` (desviación 2); aceptada en `revisiones/U09-A/ronda-1.md`.
3. **«Estado del último despliegue» de U09-T02.** Se lee como la lectura del clúster y la concordancia de `GET /api/paises` (`lectura`, `concuerda`, `ultimoDespliegueId`), sin llamar al historial. `bitacoras/U09-A.md` (desviación 3); aceptada en `revisiones/U09-A/ronda-1.md`.
4. **Prueba `HistorialEscapaElPais` reforzada con `a/b?c` (C-133) y criterios enmendados de CA-1 (arquitectura, C-135) y CA-2 (uso en vez de texto, C-134).** Con solo `p e` la mutación del escape sobrevivía; la prueba se reforzó (aceptada en `revisiones/U09-A/ronda-1.md`, desviación 6). El CA-2 (uso de `ConfiguracionApi.UrlBase`, no el texto de la clave) lo enmendó el orquestador (`revisiones/U09-A/ronda-3.md`: «cerrado por la enmienda del orquestador», que remite a su entrada en `aidlc-docs/audit.md` del 2026-11-28T06:10Z) y el CA-1, neutro en la máquina, también (`revisiones/U09-A/ronda-4.md`: «cerrado por la enmienda del CA-1»). C-135 la propone el revisor en `revisiones/U09-A/ronda-3.md`.
5. **U09-A, F-04: el arranque de la aplicación se dejó para U09-C y U09-D.** Ninguna prueba de U09-A arrancaba la aplicación; el revisor lo marcó AMARILLO y, por arbitraje del orquestador, quedó para U09-C (`revisiones/U09-A/ronda-1-respuesta.md`: «Fuera de alcance: queda para U09-C»; `revisiones/U09-A/ronda-2.md` y `ronda-3.md`: no bloquea). U09-C lo probó como proceso (`ArranqueTest`) y U09-D lo probó en la imagen (`bitacoras/U09-D.md`, CA-4: `API_NO_DISPONIBLE`).
6. **U09-T06 interpretado con los campos `coreCompatible` y `compatible` de la API.** El `grep` del plan debía encontrar solo llamadas a `ApiSynkra`, pero el contrato trae `CoreCompatible` y `Compatible` y la cabecera de columna «Core compatible» también contiene «compatib». U09-B: `bitacoras/U09-B.md` (desviación 1) y `revisiones/U09-B/ronda-1.md` (VERDE; la contradicción entre el esperado del CA-5 y la decisión 6 es la candidata C-141); U09-C: `bitacoras/U09-C.md` (decisión 10: los textos visibles usan «Aceptado» y «Core requerido»). U09-D enmendó el `grep` para ignorar el texto entre etiquetas (`bitacoras/U09-D.md`, CA-1).
7. **Reparto en paralelo con tres archivos comunes idénticos; la subida de JAR (U09-T03) y la vuelta atrás (U09-T05) en U09-C.** U09-B y U09-C corrieron en paralelo sobre la misma base, con archivos comunes escritos igual en las dos ramas para que git los fusionara sin conflicto (`tareas/U09-B-catalogo-detalle.md` y `tareas/U09-C-desplegar.md`, «Comunes, idénticos en las dos ramas»). Por eso los criterios del plan de T03 y T05 se cumplen en la unión y los comprobó U09-D (CA-1 de U09-D; `bitacoras/U09-D.md`). El enlace del menú a «Desplegar» llevó a «No existe esta página» hasta fusionar U09-C (`bitacoras/U09-B.md`, desviaciones 5 y 6). Aceptadas por el revisor al dar VERDE a U09-B (ronda 1) y a U09-C (ronda 2).
8. **U09-C: interpretación de «la reversión llama a la API solo después de confirmar»; tope de 25 MB; handler simulado ampliado.** «Abrir `/despliegues/{id}/volver` solo lee; "Preparar la vuelta" crea el plan; "Confirmar la vuelta" lo aplica» (`bitacoras/U09-C.md`, U09-T05); la subida tiene un tope de transporte de 25 MB, por encima de los 20 MB de la API (el revisor halló una `IOException` sin capturar con más de 25 MB en `revisiones/U09-C/ronda-1.md`; el VERDE de `ronda-2.md` la da por atendida); `ManejadorHttpSimulado` ganó `Cuerpos`, `TiposContenido`, `Usuarios`, `Partes`, `RespondeSegunCuerpo` y `Retiene` (`bitacoras/U09-C.md`; `revisiones/U09-C/ronda-1.md`: «lo que ya hacía sigue igual»). Aceptadas con el VERDE de `revisiones/U09-C/ronda-2.md`.
9. **U09-D: restauración con red de `Microsoft.AspNetCore.App.Internal.Assets`.** La decisión 4 pedía copiar solo el `.csproj` y restaurar; así la imagen quedaba sin `blazor.web.js` (404). Se pasó a `COPY . .` antes del `restore`, y el paquete se descarga desde nuget.org dentro de `docker build`, la única descarga. `bitacoras/U09-D.md` («Hallazgo»); el orquestador enmendó la tarea para aceptarlo y el revisor lo verificó (`revisiones/U09-D/ronda-1.md` y `ronda-2.md`, criterio 3).
10. **U09-D: `kubeconform` sustituido.** U09-T08 pide `kubeconform -strict -summary`, que no está instalado (como en U08-B y U08-C); lo sustituyen `scripts/verificar-front.py` sin clúster y el `--dry-run=server` de `desplegar.sh` (`bitacoras/U09-D.md`, CA-5; `tareas/U09-D-imagen-manifiesto.md`). VERDE en `revisiones/U09-D/ronda-2.md`.
11. **U09-D: sondas sobre `/app.css`.** Las sondas del Deployment del front piden un archivo estático para que una API caída no reinicie el front (`tareas/U09-D-imagen-manifiesto.md`, decisión 6); no hay health checks nuevos. VERDE en `revisiones/U09-D/ronda-2.md`.
12. **U09-D: claves de Data Protection en memoria.** Con una sola réplica se aceptan los avisos `Using an in-memory repository` y `No XML encryptor configured` (decisión 5 de U09-D; `bitacoras/U09-D.md`, CA-4); las claves se pierden al reiniciar. No hay pronunciamiento explícito del revisor más allá del VERDE de `revisiones/U09-D/ronda-2.md`.
13. **U09-D: el cambio de `desplegar.sh`.** El script elige cada Deployment por nombre (el del backend ya no se toma por posición) y, tras la ronda 1, `corre` filtra los pods en `Running` (F-02). `revisiones/U09-D/ronda-1.md` («Sobre el arreglo de `desplegar.sh`: correcto») y `ronda-2.md` (F-02 cerrado).
14. **U09-E: el recorrido no siguió el guion en dos puntos.** (a) En el paso 3 el responsable pulsó «Preparar plan» antes de confirmar el veredicto en pantalla, así que el `POST /api/despliegues` cayó en el archivo del paso 3 y el paso 4 quedó sin llamadas. (b) D1 (#6) quedó creado por `anonimo` porque el campo «Usuario» no tenía `ana`. Anotadas en `bitacoras/U09-E.md` (fase 2); el revisor de U09-E aún no las ha juzgado.
15. **U09-D, CA-1: el filtro `resto`.** La primera corrida de U09-D anotó `resto=0` en lugar de `1` por el texto del encabezado; la enmienda de la tarea cambió el `grep` y hoy sale `resto=1` (`evidencia/filtros.txt`). `bitacoras/U09-D.md` («Ronda 1, segunda parte»).

## Trazabilidad

| Historia | Tareas del plan | Tarea del loop que la entregó |
|---|---|---|
| H-25 | U09-T01 (proyecto y cliente) | U09-A |
| H-25 | U09-T02 (Vista general) | U09-A |
| H-25 | U09-T03 (Catálogo y subida) | U09-B (Catálogo) y U09-C (subida) |
| H-25 | U09-T04 (Desplegar) | U09-C |
| H-25 | U09-T05 (Detalle y vuelta atrás) | U09-B (Detalle) y U09-C (vuelta atrás) |
| H-25 | U09-T06 (sin reglas de versión) | U09-B y U09-C (el `grep` unido, U09-D) |
| H-25 | U09-T09 (recorrido y resumen) | U09-E |
| H-28 (contribuye) | U09-T07 (imagen sin root) | U09-D |
| H-26 (contribuye) | U09-T08 (manifiesto) | U09-D |

## Tareas

| Tarea | Qué construyó | Tareas del plan | PR de fusión | Rondas (veredicto de cada informe) |
|---|---|---|---|---|
| U09-A | Proyecto Blazor Server, cliente `ApiSynkra`, pantalla «Vista general», proyecto de pruebas | U09-T01, U09-T02 | #110 (`0910a09`) | ronda-1 NO-VERDE, ronda-2 NO-VERDE, ronda-3 NO-VERDE, ronda-4 VERDE |
| U09-B | Pantallas «Catálogo» y «Detalle» | U09-T03 (lectura), U09-T05 (lectura), U09-T06 | #114 (`00c54ef`) | ronda-1 VERDE |
| U09-C | Pantalla «Desplegar», subida de plugin y vuelta atrás; prueba de arranque | U09-T03 (subida), U09-T04, U09-T05 (vuelta), U09-T06 | #115 (`5e00878`) | ronda-1 NO-VERDE, ronda-2 VERDE |
| U09-D | Imagen del front sin root, manifiesto en `deploy/base/front/` y overlay `kind`, `desplegar.sh` | U09-T07, U09-T08 | #119 (`70b7af1`) | ronda-1 NO-VERDE, ronda-2 VERDE |
| U09-E | Recorrido de la demo y este resumen | U09-T09 | pendiente (lo cierra el orquestador) | pendiente |

PR y fusiones: salida de `git log --merges --oneline` y `gh pr list --state merged` en `evidencia/tareas.txt`. Rondas y veredictos: `ls revisiones/U09-*` y la primera línea `VEREDICTO` de cada informe, también en `evidencia/tareas.txt`; los informes `ronda-N-respuesta.md` no se cuentan.

## Candidatas abiertas

Salen de `grep` sobre las dos `CANDIDATAS.md` (comando y salida completa en `evidencia/candidatas.txt`): las filas cuyo «Salió de» nombra una revisión de `U09`. Las de la columna «Fuente» con `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` salen de la del orquestador (solo lectura); la de `main` trae las mismas menos C-147 y C-148.

| Id | Salió de | A quién va | Estado | Fuente |
|---|---|---|---|---|
| C-133 | Revisión de U09-A, ronda 1 | Revisor | Aceptada por el orquestador: se aplica al escribir U09-B a U09-D | `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` |
| C-134 | Revisión de U09-A, ronda 2 | Revisor | Aceptada por el orquestador: se aplica al escribir U09-B a U09-D | `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` |
| C-135 | Revisión de U09-A, ronda 3 (F-08) | Revisor | Aceptada: se aplica al escribir U09-B a U09-D | `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` |
| C-141 | Revisión de U09-B, ronda 1 (F-01 a F-04, AMARILLO) | Revisor | Aceptada como candidata: no bloquea | `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` |
| C-142 | Revisión de U09-C, ronda 1 (F-04, F-05, F-08, AMARILLO) | Revisor | Aceptada como candidata: no bloquea | `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` |
| C-145 | Revisión de U09-C, ronda 2 (F-09 a F-12, AMARILLO) | Revisor | Aceptada como candidata: no bloquea | `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` |
| C-147 | Revisión de U09-D, ronda 1 (F-03 y F-04, AMARILLO) | Revisor | Aceptada como candidata: no bloquea | `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` |
| C-148 | Revisión de U09-D, ronda 2 (F-06, AMARILLO) | Revisor | Aceptada como candidata: no bloquea | `$HOME/Projects/Master/wt-orq-U04/CANDIDATAS.md` |
| C-133 | Revisión de U09-A, ronda 1 | Revisor | Aceptada por el orquestador: se aplica al escribir U09-B a U09-D | `CANDIDATAS.md` de `main` |
| C-134 | Revisión de U09-A, ronda 2 | Revisor | Aceptada por el orquestador: se aplica al escribir U09-B a U09-D | `CANDIDATAS.md` de `main` |
| C-135 | Revisión de U09-A, ronda 3 (F-08) | Revisor | Aceptada: se aplica al escribir U09-B a U09-D | `CANDIDATAS.md` de `main` |
| C-141 | Revisión de U09-B, ronda 1 (F-01 a F-04, AMARILLO) | Revisor | Aceptada como candidata: no bloquea | `CANDIDATAS.md` de `main` |
| C-142 | Revisión de U09-C, ronda 1 (F-04, F-05, F-08, AMARILLO) | Revisor | Aceptada como candidata: no bloquea | `CANDIDATAS.md` de `main` |
| C-145 | Revisión de U09-C, ronda 2 (F-09 a F-12, AMARILLO) | Revisor | Aceptada como candidata: no bloquea | `CANDIDATAS.md` de `main` |

El texto completo de cada fila está en `evidencia/candidatas.txt`. C-133 a C-135 se aplicaron al escribir U09-B a U09-D; C-141, C-142, C-145, C-147 y C-148 son pulidos aceptados como candidatas que no bloquean. Esta tarea no abre ni cierra candidatas.

## Cifras y su fuente

| cifra | ruta | cadena |
|---|---|---|
| 23 pruebas de U09-A en la ronda 1 | `revisiones/U09-A/ronda-1.md` | `23 de 23` |
| 29 pruebas de U09-A al cierre | `revisiones/U09-A/ronda-3.md` | `29 de 29 pruebas sin saltos` |
| 14 mutaciones de U09-A | `revisiones/U09-A/ronda-3.md` | `las 14 mutaciones caen` |
| 64 pruebas de U09-B | `revisiones/U09-B/ronda-1.md` | `Passed! 64/64, Skipped 0` |
| 13 mutaciones de U09-B | `revisiones/U09-B/ronda-1.md` | `Las 13 mutaciones dan` |
| 77 pruebas de U09-C citadas por el revisor | `revisiones/U09-C/ronda-1.md` | `Passed! 77/77` |
| 82 pruebas de U09-C | `revisiones/U09-C/ronda-2.md` | `pasa: 82/82` |
| 117 pruebas de la unión (revisor de U09-C) | `revisiones/U09-C/ronda-2.md` | `da 117/117 con` |
| 117 pruebas de U09-D (revisor) | `revisiones/U09-D/ronda-2.md` | `con 117/117` |
| 112 que decía la tarea de U09-D | `bitacoras/U09-D.md` | `la tarea decía 112` |
| 24 que decía la tarea de U09-D para `CatalogoTest` | `bitacoras/U09-D.md` | `la tarea decía 24` |
| 17 que decía la tarea de U09-D para `DesplegarTest` | `bitacoras/U09-D.md` | `decía 17` |
| 117 pruebas hoy | `aidlc-docs/construction/U09-front/code/evidencia/pruebas.txt` | `Total:   117` |
| 25 pruebas de `CatalogoTest` hoy | `aidlc-docs/construction/U09-front/code/evidencia/filtros.txt` | `Total:    25` |
| 21 pruebas de `DesplegarTest` hoy | `aidlc-docs/construction/U09-front/code/evidencia/filtros.txt` | `Passed:    21` |
| `resourceVersion` 11973 (Deployment) | `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-07-cu4-rechazo.txt` | `11973` |
| `resourceVersion` 11915 (ConfigMap) | `aidlc-docs/construction/U09-front/code/evidencia/recorrido/paso-06-cu2-listo.txt` | `11915` |
| 4 informes de ronda de U09-A | `aidlc-docs/construction/U09-front/code/evidencia/tareas.txt` | `ronda-4.md` |
| 3 objetos del front en el manifiesto | `aidlc-docs/construction/U09-front/code/evidencia/verificadores.txt` | `OK front: 3 objetos` |
| 25 MB de tope de la subida | `bitacoras/U09-C.md` | `Tope de 25 MB` |
| 20 MB de la API | `bitacoras/U09-C.md` | `los 20 MB de la API` |
| 2026-11-10, fin de soporte de .NET 8 | `bitacoras/U09-A.md` | `salió de soporte el 2026-11-10` |
| 12:54:32 UTC, D2 fallido | `bitacoras/U09-E.md` | `Fallido a las 12:54:32 UTC` |
| 3 s de la reversión | `bitacoras/U09-E.md` | `Listo a los 3 s` |
