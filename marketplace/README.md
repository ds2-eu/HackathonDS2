# Marketplace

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
* Publish the agent as an **on-premise** asset in the Marketplace.
  Log in to the Marketplace at <https://marketplacefrontend.central.ds2.icelab.cloud/> using the ds2 user and password provided and follow the instructions at 
<https://ds2-eu.github.io/documentation/modules/PORTAL/#13a-creating-an-on-premise-asset>
