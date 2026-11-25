# Hackathon Module Deployment Guide

Deploy your hackathon application to Kubernetes using the shared Helm chart and FluxCD.

## Overview

During the hackathon, developers deploy their applications using a standardized Kubernetes deployment mechanism based on **Helm** and **FluxCD**.

A shared Helm chart provides the common deployment infrastructure. Developers only need to build their application, publish their container image, and configure the deployment using the provided `HelmRelease` template.

This approach allows you to focus on building your solution instead of managing Kubernetes resources from scratch.

## Deployment architecture

The deployment process follows this workflow:

1. Develop your application.
2. Build your container image and export to file
3. Configure your HelmChart and HelmRelease.
4. Publish the chart and image to Marketplace.
5. Ask DS2 Hackathon Mentors for deployment
6. Test your application.

---

## Helm Chart

Navigate to the chart/ folder and find the hackathonmodule/ folder which is the chart template to be used for the agent being developed.

1. Update all names as per the name of the agent or app:

    * For ease of use, if you are using a Linux machine you can run the script 'upatechart.sh'. This will replace all entries of hackathonmodule with
      the name of your agent. For ease of use, we left modulecomponent1 as it is, which represents a single sub-component of your app, ie. only one running service vs frontend, backend, db ...

    

    * Change the hackathonmodule/ folder to the name of your agent ie. myagent/
    * Edit hackathonmodule/Chart.yaml and change the name of the chart ie. 'name: myagent'
    * Edit the hackathonmodule/templates/hackathonmodulecomponent1.yaml and change hackathonmodule to your agent name ie. 'myagent'
        ```bash
        sed -i 's/hackathonmodule/myagent/g' hackathonmodulecomponent1.yaml
        ```
    * Change the hackathonmodulecomponent1.yaml as per the name of the agent ie. 'myagentmodulecomponent1.yaml'
    

## 2. Deployment template

Use the following HelmRelease template to deploy your hackathon component:

```yaml
apiVersion: helm.toolkit.fluxcd.io/v2
kind: HelmRelease
metadata:
  name: {{ .Release.Name }}-hackathonmodulecomponent1
  namespace: {{ .Release.Namespace }}
spec:
  interval: 10m
  chart:
    spec:
      chart: ./charts/ds2modulebase4
      version: '1.0.0'
      sourceRef:
        kind: GitRepository
        name: ds2charts
        namespace: ds2
      interval: 10m
  values:
    app:
      name: hackathonmodulecomponent1
      port: 80
      env: true
    image:
      name: hackathonmodulecomponent1
      tag: "0.0.1"
    service:
      port: 8080
    module:
      name: {{ .Release.Name }}
    {{- toYaml .Values.hackathonmodulecomponent1 | nindent 4 }}
```

> **Important:** This is a Helm template, not a plain Kubernetes YAML file. The template variables are evaluated by Helm when the release is rendered.

---



## 2. Configuration reference

### Metadata

```yaml
metadata:
  name: {{ .Release.Name }}-hackathonmodulecomponent1
  namespace: {{ .Release.Namespace }}
```

| Parameter | Description |
|---|---|
| `metadata.name` | Name of the HelmRelease resource. |
| `metadata.namespace` | Namespace in which the HelmRelease is created. |

Chnage the .Release.Name 

### Reconciliation interval - DO NOT CHANGE

```yaml
spec:
  interval: 10m
```

FluxCD periodically reconciles the HelmRelease to ensure the deployed resources match the desired state.

| Parameter | Description |
|---|---|
| `interval` | Reconciliation interval. The example uses 10 minutes. |

### Helm chart - DO NOT CHANGE

```yaml
chart:
  spec:
    chart: ./charts/ds2modulebase4
    version: '1.0.0'
    sourceRef:
      kind: GitRepository
      name: ds2charts
      namespace: ds2
    interval: 10m
```

This configuration references the shared Helm chart used to deploy your application.

| Parameter | Description |
|---|---|
| `chart` | Chart path used for the deployment. |
| `version` | Version of the shared Helm chart. |
| `sourceRef.kind` | Type of chart source (`GitRepository`). |
| `sourceRef.name` | Name of the GitRepository containing the chart. |
| `sourceRef.namespace` | Namespace where the GitRepository source is configured. |
| `interval` | Chart source reconciliation interval. |

> **Do not modify the shared chart reference** unless the hackathon organizers instruct you to do so.

### Application configuration - TO CHANGE

```yaml
app:
  name: hackathonmodulecomponent1
  port: 80
  env: true
```

| Parameter | Description |
|---|---|
| `app.name` | Application component name. |
| `app.port` | Application port configured for the base chart. |
| `app.env` | Enables the environment configuration feature supported by the chart. |

### Container image

```yaml
image:
  name: hackathonmodulecomponent1
  tag: "0.0.1"
```

| Parameter | Description |
|---|---|
| `image.name` | Container image name. |
| `image.tag` | Container image tag/version. |

Developers are responsible for building and publishing their container images.

Make sure the image name and tag in the HelmRelease match the image published to your container registry.

### Service configuration

```yaml
service:
  port: 8080
```

| Parameter | Description |
|---|---|
| `service.port` | Kubernetes Service port configured by the base chart. |

The example uses `app.port: 80` and `service.port: 8080`. Verify how the shared chart maps these values to the container port and Kubernetes Service.

### Module configuration

```yaml
module:
  name: {{ .Release.Name }}
```

This value identifies the module associated with the deployment.

The module name is dynamically derived from the Helm release name, allowing the deployment template to be reused.

---

## 3. Customizing your deployment

The template supports additional configuration through the following Helm expression:

```yaml
{{- toYaml .Values.hackathonmodulecomponent1 | nindent 4 }}
```

This expression takes the values defined under `hackathonmodulecomponent1` in the parent chart's values file and injects them into the `values` section of the HelmRelease.

It allows you to override or extend the configuration supported by the shared chart without modifying the shared chart itself.

### Example

In the parent chart's `values.yaml`, you can define additional configuration:

```yaml
hackathonmodulecomponent1:
  replicaCount: 1
  resources:
    requests:
      cpu: 100m
      memory: 128Mi
    limits:
      cpu: 500m
      memory: 512Mi
```

The template will inject these additional values into the HelmRelease.

The resulting HelmRelease values will conceptually look like this:

```yaml
values:
  app:
    name: hackathonmodulecomponent1
    port: 80
    env: true
  image:
    name: hackathonmodulecomponent1
    tag: "0.0.1"
  service:
    port: 8080
  module:
    name: my-module
  replicaCount: 1
  resources:
    requests:
      cpu: 100m
      memory: 128Mi
    limits:
      cpu: 500m
      memory: 512Mi
```

> **Note:** `replicaCount` and `resources` are illustrative examples. The available configuration keys depend on the implementation of `ds2modulebase4`. Consult the chart documentation or hackathon organizers for supported values.

---

## 4. Developer workflow

### Step 1 — Develop your application

Implement your application and ensure it can run locally or in your development environment.

### Step 2 — Build your container image

Build your container image using your project's build process.

Example:

```bash
docker build -t hackathonmodulecomponent1:0.0.1 .
```

### Step 3 — Publish your container image

Push your image to the container registry provided or approved for the hackathon.

Ensure the image is accessible to the Kubernetes cluster.

### Step 4 — Configure the HelmRelease

Update the HelmRelease configuration as required:

- Set the correct image name.
- Set the correct image tag.
- Configure additional values supported by the shared chart.
- Keep the shared chart reference unchanged.

### Step 5 — Commit and push your changes

Commit your deployment configuration and push it to the Git repository monitored by FluxCD.

### Step 6 — Wait for FluxCD reconciliation

FluxCD will detect the configuration changes and reconcile the HelmRelease.

### Step 7 — Verify the deployment

Check the deployment status and ensure your application is running successfully.

---

## 5. Deployment validation

After pushing your configuration, validate that your component has been deployed successfully.

If you have access to `kubectl`, you can use the following commands.

### Check the HelmRelease

```bash
kubectl get helmreleases -A
```

To inspect a specific HelmRelease:

```bash
kubectl describe helmrelease <helmrelease-name> -n <namespace>
```

### Check the pods

```bash
kubectl get pods -n <namespace>
```

### Check the services

```bash
kubectl get services -n <namespace>
```

### Inspect application logs

```bash
kubectl logs <pod-name> -n <namespace>
```

> Replace `<helmrelease-name>`, `<namespace>` and `<pod-name>` with the actual values of your deployment.

---

## 6. Troubleshooting

| Issue | Possible cause | What to check |
|---|---|---|
| HelmRelease is not reconciled | FluxCD source or reconciliation issue | HelmRelease status, GitRepository status and events. |
| Image cannot be pulled | Incorrect image name, tag or registry permissions | Image availability and registry access. |
| Pod is not starting | Application configuration or runtime issue | Pod events and container logs. |
| Application is unreachable | Port mapping or Service configuration issue | Application port, Service port and chart configuration. |
| Configuration changes are not applied | Incorrect values structure or Git changes not detected | Values hierarchy, GitRepository status and HelmRelease events. |
| Helm installation fails | Chart or values configuration issue | HelmRelease status, chart version and supported values. |

---

## 7. Developer checklist

Before considering your component ready, verify the following:

- [ ] Application implemented.
- [ ] Application starts successfully.
- [ ] Application listens on the expected port.
- [ ] Container image built.
- [ ] Container image published to the registry.
- [ ] HelmRelease image name and tag updated.
- [ ] Additional configuration provided under the expected values key.
- [ ] Deployment configuration committed and pushed.
- [ ] FluxCD reconciliation successful.
- [ ] Pod running successfully.
- [ ] Service configured correctly.
- [ ] Application validated.

---

## 8. Best practices

- **Focus on your application:** Use the shared Helm chart instead of creating your own deployment resources.
- **Use versioned images:** Avoid mutable image tags such as `latest`.
- **Keep configuration minimal:** Only override values you actually need.
- **Keep configuration externalized:** Use the chart's supported values rather than hardcoding environment-specific configuration into your application.
- **Validate deployments:** Check FluxCD and Kubernetes status after every deployment.
- **Follow platform conventions:** Respect the registry, namespace, naming conventions and deployment structure provided by the hackathon organizers.

---

## 9. Quick reference

| Component | Value |
|---|---|
| Deployment mechanism | FluxCD |
| Resource type | `HelmRelease` |
| API version | `helm.toolkit.fluxcd.io/v2` |
| Shared chart | `./charts/ds2modulebase4` |
| Chart version | `1.0.0` |
| Chart source | `ds2charts` |
| Chart source namespace | `ds2` |
| Reconciliation interval | `10m` |

---

## Happy hacking! 🚀

Build your application, publish your image, configure your HelmRelease and let FluxCD handle the deployment.

Focus on delivering your solution — the platform takes care of the deployment infrastructure.

