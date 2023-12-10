# How to run service locally

## Requarements

## 1. GraphViz

It is necessary to install the GraphViz package to launch the service successfully.
Precompiled packages are no longer available from GraphViz. You can install this package using binaries provided by third-party sites.
<br>You can find more detailed information about GraphViz installation on the [official site](https://graphviz.org/download/)

## 2. Docker App

Archinsight uses some services that are recommended to run using docker containers. To do this, you need to install Docker Desktop.

Docker Desktop enables you to create, distribute, and execute containerized applications and microservices. Docker Desktop is free for personal use.

You can find instructions on how to install Docker Desktop on your operating system on the official website at the URL https://docs.docker.com/desktop/

## 3. Envoyproxy and Postgresql DB

Archinsight uses Envoyproxy version 1.27.0 and Postgresql DB version 15.4. You can run these services using a docker-compose file. Also, you can find a link to the example of a docker-compose file on our site below.
<p>All necessary docker images will be downloaded to your computer the first time you execute docker-compose.


## 4. Java version

Archinsight uses Java version 17.

# Running Archinsight service locally on your workstation

It is necessary to start the proxy and database services before starting other services from the IDE. 
<br>For testing purposes, you can use the configuration files below:

- Docker-compose file: [docker-docker-compose_db_and_proxy.yml](examples/docker-compose_db_and_proxy.yml)
- Envoyproxy configuration: [envoy.yaml](examples/envoy.yaml)
- SQL script for database creation: [create_database.sql](examples/create_database.sql)

The catalog structure used for running Envoyproxy and Postgresql DB Server by the docker-compose is the following:
```shell
root
  |
  |-- gateway
  |     |-- envoy.yaml
  |
  |-- postgres
  |     |-- data
  |     |-- init
  |           |-- create_database.sql
  |
  |-- docker-compose_db_and_proxy.yml

```

You can use the following command to run services:
```shell
docker-compose -f docker-compose_db_and_proxy.yml up
```
By entering the following command, you can stop running services:
```shell
docker container ls --filter "name=^postgres|gateway$" --format "{{.ID}}" | xargs docker stop | xargs docker rm
```
The picture below illustrates an example of launching the services:
<p><img src="images/running_proxy_and_db.png" alt="Starting proxy and database services" width="700" />

Also, you need to set the environment variables like in the tables below:
### Editor-UI Service

| Environment Variable | Value                 | Description                                                 |
| -------------------- | --------------------- | ----------------------------------------------------------- |
| DEV_MODE             | true                  | turn on debug mode for log output                           |
| DOMAIN               | localhost:8081        |                                                             |
| IDENTITY_TOKEN       | identityid            | It must be the same as SECURITY_TOKEN in "Identity Service" |
| IDENTITY             | http://localhost:3336 | url of identity service                                     |
| LOGIN                | http://localhost:8081 | url of login service                                        |
| TRANSLATOR           | http://localhost:3334 | url of translator service                                   |
| RENDERER             | http://localhost:3335 | url of renderer service                                     |

<br>

### Identity Service

| Environment Variable  | Value                 | Description                                                  |
| --------------------- | --------------------- | ------------------------------------------------------------ |
| MICRONAUT_SERVER_PORT | 8081                  | setting port value which used by micronaut server            |
| DEV_MODE              | true                  | turn on debug mode for log output                            |
| DATABASE_HOST         | 127.0.0.1             |                                                              |
| DATABASE_PORT         | 5432                  |                                                              |
| DATABASE              | identity              |                                                              |
| DATABASE_USER         | identity_srv          |                                                              |
| DATABASE_PASSWORD     | 1234                  |                                                              |
| DOMAIN                | localhost:8081        |                                                              |
| IDENTITY_PORT         | 3336                  |                                                              |
| KID                   | test                  |                                                              |
| OAUTH_CLIENT_ID       | ''                    |                                                              |
| OAUTH_CLIENT_SECRET   | ''                    |                                                              |
| PUBLIC_HOST           | http://localhost:8081 |                                                              |
| SECURITY_TOKEN        | identityid            | It must be the same as IDENTITY_TOKEN in "Editor-UI Service" |

<br>

### Renderer Service

| Environment Variable  | Value | Description                                       |
| --------------------- | ----- | ------------------------------------------------- |
| MICRONAUT_SERVER_PORT | 3335  | setting port value which used by micronaut server |

<br>

### Translator Service

| Environment Variable  | Value | Description                                       |
| --------------------- | ----- | ------------------------------------------------- |
| MICRONAUT_SERVER_PORT | 3334  | setting port value which used by micronaut server |

After these services have successfully started and all environment variables are set up, you can launch the remaining services from the IDE console.
<p>After starting the "Identity" service, the table "userdata" will be created in the database. After this, it is necessary to add a test user to the table. The email address of the test user should be y_menya@emaila.net.</p>
You need to specify an avatar too. You can use the following pictures as an avatar: "static/test-avatar. jpeg".
<br><img src="images/test_user.png" alt="Example of test user" width="700" />

The DB will save data in the directory "postgres/data". So, you will not need to create a test user again during subsequent launches.
<p>After all these manipulations, you can access the service at http://localhost:8080.</p>
The site will look like this:
<p><img src="images/archinsight-service_before_login.png" alt="Archinsight main page before login" width="700" />

Click on the "Test Login" to log in as a test user. After successful login, you will see that the "Sign in with Google" icon changes to the test user's avatar:
<p><img src="images/archinsight-service_after_login.png" alt="Archinsight main page after login" width="700" /></p>
If this doesn't take place, try refreshing the page.