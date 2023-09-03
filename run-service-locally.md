[back to the first page](index.md)
# How to run service locally

## Requarements
For the service to work correctly, you need to install the Graphviz package.
<br>GraphViz do not provide precompiled packages any more. You can install this package using binaries provided by third-party sites.
Bellow 
<br>Below are examples of installing this package for several operating systems
<br>
<br> You can find more detailed information about GraphViz installation on the [official site](https://graphviz.org/download/)

### MacOS:
You can install GraphViz to MacOS using one of the package managers: MacPorts or Homebrew

1. Installation using MacPort.
<br>MacPorts provides both stable and development versions of Graphviz. These can be installed using ports graphviz or graphviz-devel:

    ```shell
    sudo port install graphviz
    ``` 

2. Installation using Homebrew:
 
    ```shell
    brew install graphviz
    ```

### Linux:

```shell
sudo apt install graphviz
or
sudo yum install graphviz
```
<br>

---
<p>If you want to run service using docker images, you need to have docker app installed.</p>

## Run service from IDE
By default, services start and start listening the same port 8080, which does not allow you to start all services from the IDE at the same time.
<br> To avoid this you need to set following environment variables:

<table>
    <thead>
        <tr>
            <th align="center">Service</th>
            <th align="center">Environment Variable</th>
            <th align="center">Description</th>
        </tr>
    </thead>
    <tbody>
        <tr>
            <td rowspan=3> editor-ui </td>
            <td>COMPILER=http://localhost:3334</td>
            <td> url of translator service </td>
        </tr>
        <tr>
            <td>RENDERER=http://localhost:3335</td>
            <td> url of renderer service </td>
        </tr>
        <tr>
            <td>DEV_MODE=true</td>
            <td> turn on debug mode for log output </td>
        </tr>
        <tr>
            <td> renderer </td>
            <td>MICRONAUT_SERVER_PORT=3335</td>
            <td> setting port value which used by micronaut server </td>
        </tr>
        <tr>
            <td> translator </td>
            <td>MICRONAUT_SERVER_PORT=3334</td>
            <td> setting port value which used by micronaut server </td>
        </tr>
</table>

## Run service using docker conteiners
You can run Archinsight using docker containers. They can be run separately from each other or using a docker-compose file.
<br>But before that, you need to build them. To do this, you need to run the following command:
```bash
./gradlew clean dockerBuild
```
This will build the docker images for the translator, renderer and editor-ui and place them into local docker repository. You can see how the build result will look like in the picture below:
<p><img src="images/docker_descktop.png" alt="Local repository: assembled images" width="700" />

After this you can run all services using following commands:
```shell
docker run -p 3333:8080 lonelylockley/archinsight:translator-1.1.1-SNAPSHOT

docker run -p 3334:8080 lonelylockley/archinsight:renderer-1.1.1-SNAPSHOT
```
<p>To start editor-ui service you need to set the COMPILER and RENDERER environment variables which point to the translator and renderer servers as it shows in the pictures below (but don't forget to change the IP from example to your server's IP):</p>

```shell
docker run -p 3335:8080 -e COMPILER='http://192.168.1.108:3333' -e RENDERER='http://192.168.1.108:3334' lonelylockley/archinsight:editor-ui-1.1.1-SNAPSHOT
```
<br>You can also use docker-compose.yml to start the archinsight service with the following command:

```shell
docker-compose -f path_to_file/docker-compose.yml up
```
You can use example of [docker-compose.yml](examples/docker-compose.yml) for your tests

Once launched, you can access the site at the URL http://localhost:3335
<br>The site will look like this:
<p><img src="images/archinsight-service.png" alt="Archinsight Editor-UI" width="700" />

[back to the first page](index.md)