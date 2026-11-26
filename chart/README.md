# Hackathon Module Chart Design and Publishing Guide

Create your hackathon agent Containerisation Helm chart using the shared example.

## Overview

During the hackathon, developers will package their agents using a standardized Kubernetes deployment mechanism based on **DS2 Containerisation** which is based n **Helm** and **FluxCD**.

A shared Helm chart provides the common deployment infrastructure. Developers only need to build their application, create their container image, configure the deployment using the provided `Helm` template and upload to **DS2 Module Marketplace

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

   For ease of use, if you are using a Linux machine you can run the script 'upatechart.sh'. This will replace all entries of hackathonmodule with
   the name of your agent. For ease of use, we left modulecomponent1 as it is, which represents a single sub-component of your app,
   ie. only one running service vs frontend, backend, db ...
      ```bash
      ./updatechart.sh myagent
      ```
    If not able to run the script developers can manually update all names:
    * Change the hackathonmodule/ folder to the name of your agent ie. myagent/
    * Edit hackathonmodule/Chart.yaml and change the name of the chart ie. 'name: myagent'
    * Edit the hackathonmodule/templates/hackathonmodulecomponent1.yaml and change all entries of 'hackathonmodule' to your agent name ie. 'myagent'
    * Change the hackathonmodulecomponent1.yaml as per the name of the agent ie. 'myagentmodulecomponent1.yaml'
    

2. Update the HelmRelease template
   Navigate to the templates/ folder inside the chart, and edit the 'myagentcomponent1.yaml' where myagent is the name of the agent being developed,
   used in the previous step.

   
   Update the following sections of the helmrelease yaml file. 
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

### Application Configuration

```yaml
app:
  name: hackathonmodulecomponent1 
  port: 80
  env: true
```

| Parameter | Description | Changes |
|---|---|---|
| `app.name` | Application component name. | This one has already been changed in the first step |
| `app.port` | Application port configured for the base chart. | Change to your container port, the port where your agent is listening |
| `app.env` | Enables the environment configuration feature supported by the chart. | Set to true if you need env parameters for the agent |

### Container image

```yaml
image:
  name: hackathonmodulecomponent1
  tag: "0.0.1"
```

| Parameter | Description | Changes |
|---|---|---|
| `image.name` | Container image name. | Change to the name of the container image created |
| `image.tag` | Container image tag/version. | Change to the tag of the container image created. Always use a tag |

The container images will be uploaded during the Marketplace publishing steps.

### Service configuration

```yaml
service:
  port: 8080
```

| Parameter | Description | Changes |
|---|---|---|
| `service.port` | Kubernetes Service port configured by the base chart. | Change if you want to expose the agent using a different port if not, you can leave the default value|

### Module configuration

```yaml
module:
  name: {{ .Release.Name }}
```

This value identifies the module associated with the deployment.

The module name is dynamically derived from the Helm release name, allowing the deployment template to be reused. Developers don't have to change this value.

---

### Env Variables

The template supports additional configuration through the following Helm expression:

```yaml
{{- toYaml .Values.hackathonmodulecomponent1 | nindent 4 }}
```

This expression takes the values defined under `hackathonmodulecomponent1` in the chart's values file at /hackathonmodule/values.yaml, and injects them into the `values` section of the HelmRelease as env variables for the container.

#### If users need to use env variables for agent configuration:

* Use env variables and allow to set them during deployment time
  * Add any variable needed in the myagent/values.yaml file, under the myagentmodulecomponent1.config
  ```bash
  hackathonmodulecomponent1:
    config:
      DEMO_PARAM1: "The demo Parameter 1"
      DEMO_PARAM2: "The demo Parameter 2"
      ...
  ```
or

* Use env variables but hardcode them in the release yaml file without allowing users to change them during deployment time
  * Delete the contents of the values files and leave only the commented '# values' line
  * Delete the {{- toYaml .Values.hackathonmodulecomponent1 | nindent 4 }} line in the templates/hackathonmodulecomponent1.yaml file
  * Add a new config section under the values section of templates/hackathonmodulecomponent1.yaml:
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
     name: {{ .Release.Name }}
   config:
     DEMO_PARAM1: "The demo Parameter 1"
     DEMO_PARAM2: "The demo Parameter 2"
     ...

or
* Use a mix of env variables during deployment time and hardcoded
  * Add any variable needed in the myagent/values.yaml file, under the myagentmodulecomponent1.config
     ```bash
     hackathonmodulecomponent1:
       config:
         DEMO_PARAM1: "The demo Parameter 1"
         DEMO_PARAM2: "The demo Parameter 2"
         ...
     ```
   * Delete the {{- toYaml .Values.hackathonmodulecomponent1 | nindent 4 }} line in the templates/hackathonmodulecomponent1.yaml file
   * Add a new config section under the values section of templates/hackathonmodulecomponent1.yaml:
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
        name: {{ .Release.Name }}
      config:
        DEMO_PARAM3: "The demo Parameter 3"
        DEMO_PARAM4: "The demo Parameter 4"
        ...
   * Add the line {{- toYaml .Values.hackathonmodulecomponent1.config | nindent 6 }} at the bottom, notice it's different from the original one.

#### If your agent does not need any env variable:
* Set app.env to false
* Delete the contents of the values file, leave only the commented '# values' line
* Delete the {{- toYaml .Values.hackathonmodulecomponent1 | nindent 4 }} line in the templates/hackathonmodulecomponent1.yaml file


## Marketplace

Once the chart is ready, you need to publish the agent in the **DS2 Module Marketplace**.

The basic steps are:
* Create a zip file from the chart. Developers need to zip the contents of the chart folder. That is, if the chart is myagent/ , ie. :
  ```bash
  zip -r myagent/*
  ```
* Export the container image as a tar file, ie. :
  ```bash
  docker save -o myimagename.tar ghcr.io/myimage:1.0.0
  ```
* Log in to the Marketplace at <https://marketplacefrontend.central.ds2.icelab.cloud/> using the ds2 user and password provided and follow the instructions at <https://ds2-eu.github.io/documentation/modules/PORTAL/#13a-creating-an-on-premise-asset>



## Happy hacking! 🚀

Build your application, publish your image, configure your HelmRelease and let FluxCD handle the deployment.

Focus on delivering your solution — the platform takes care of the deployment infrastructure.

