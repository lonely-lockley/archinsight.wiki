[back to the first page](index.md)
# Description

Insight language is a DSL (Domain Specific Language) to translate C4 Model description into DOT language, that can be rendered by Graphviz. At this point, Insight supports only the first two levels of C4.

## Abstract
The following is an abstract grammar of Insight language. Keywords are shown in bold and parameter names in italic. Parentheses ( and ) indicate grouping when needed. Square brackets [ and ] enclose optional items. Vertical bars | separate alternatives. Curving arrow symbol means new line `↪` and arrow `→` means a single TAB character or four whitespaces.

|||
|---|---|
| level | (**context \| container**) ID `↪` _definitions_ |
| context _definitions_ | [**ext \| external**] **system** ID `↪` _attributes_ |
||(**person** \| **user**) ID `↪` _attributes_ |
|| ID -> ID `↪` _attributes_ |
|| ID ~> ID `↪` _attributes_ |
| container _definitions_ | [(**ext \| external**)] **service** ID `↪` _attributes_ |
|| [(**ext \| external**)] **storage** ID `↪` _attributes_ |
|| ID -> ID `↪` _attributes_ |
|| ID ~> ID `↪` _attributes_ |
|| **module** ID **contains** _list_ |
| _list_ | ID [','] [_list_] |
| _attributes_ | _attribute_ `↪` [_attributes_] |
| _attribute_ | `→` _key_ = _value_ |
| _key_ | (**name** \| **tech** \| **technology** \| **desc** \| **description** ) |
| _value_ | arbitrary text [`↪` `→` `→` arbitrary text] |

## Keywords
The keywords **context**, **container**, **ext**, **external**, **person**, **user**, **service**, **storage**, **name**, **tech**, **technology**, **desc**, **description**, **module** and **contains** are case sensitive.

## Identifiers
_ID_ is a unique element identifier and should match following criteria:
* Start with a lower english letter [a-z]
* Followed by zero or more english letters, digits and underscores [a-zA-Z0-9_]*

Identifiers are case sensitive.

## Comments
Comments are allowed anywhere except string literals where the will be considered as a part of a string. Insight supports python-styled comments starting with double sharp symbol: ##.

Example:
```
context comments

## A comment
system test  ## Another comment
    name = Test system ## Not a comment
```

## String literals
String literals are used to set a value to an attribute. This an arbitrary text: single or multiline.

Example:
```
context literals

system single
    name = Single line attribute value example
    desc = Some description

system multi
    name = Multiline attribute value example
    desc = First line
        Second line
        Third line
```

## Links
To make a link between two elements one of two operators used:
* -> to define a synchronous communication (HTTP for example)
* ~> to define an asynchronous communication (Kafka for example)

Links have **name**, **technology** (**tech**) and **description** (**desc**) attributes. All attributes are optional.
Links always connect two defined earlier _IDs_. If inexistent _ID_ referenced with link operator, a compiler exception will be thrown.
There can be more, then a single link between two _IDs_.

Example:
```
context links

system source
    name = Source system
system target
    name = Target system
source -> target
    tech = HTTP, REST
    desc = A synchronous request from source to target
target ~> source
    tech = Kafka, JSON
    desc = An asynchronous response from target to source
```

## Modules
A Module element can be added to Container diagram and is used to group elements into some logical structure. Modules cannot be linked.

Example
```
container modules

service front
    name = Frontend

service first
    name = First

service second
    name = Second

module back contains first, second
    name = Backend

front -> first
front -> second
```

## Annotations
Annotation is a special directive for Archinsight. It is applied to an element and starts with an `@` symbol, followed by annotation name and zero or more parameters in parentheses. Different parameters are separated by a comma.

### @attribute
An `@attribute` annotation can be used on **system**, **service**, **storage**, **user** (**person**) and Link elements. This allows a user to add or override element attributes directly in Graphviz. Using attributes is sometimes needed to improve schema presentation.

Any Graphviz node or link attribute supported.

Example:
```
context attributes

@attribute(width=3)
system source
    name = Source system
@attribute(width=3,height=3)
system target
    name = Target system
@attribute(style=dotted,arrowhead=diamond)
source -> target
    tech = HTTP, REST
target ~> source
    tech = Kafka, JSON
```

## Levels

Each Insight definition must start with a keyword defining a C4 level: **context** or **container** followed by a project identifier.

### Context
Context level (L1) describes a system and how it communicates with external world. Besides that, L1 defines person actors interacting with a system. In Insight language context level uses following entities to describe internal and external elements of an architecture:
* **system** - a current system that is going to be described
* (**ext** | **external**) **system** - a system that can be considered as external to a described one
* (**person** | **user**) - an actor interacting with a system

Context level entities have name, technology (tech) and description (desc) attributes. A **name** attribute is required, other ones are optional.

Archinsight context (in it's final implementation) can be described in this way:
```
context archinsight

person usr
    name = User

ext system github
    name = Github
    desc = Git storage for
        project files, PR and
        user management

@attribute(width=4)
system front
    name = Archinsight Frontend
    desc = Authenticate, work with
        Insight code, view generated
        diagrams

@attribute(width=3)
system back
    name = Archinsight Backend
    desc = Works with user profile,
        translate and check Insight code
        to DOT markup, work with Git
        repositories

ext system google
    name = Google ID
    desc = Oauth 2.0 provider

back -> google
    tech = HTTP
    desc = Get public certs in PEM format to
        verivy token integrity
        https://www.googleapis.com/oauth2/v1/certs

front -> back
    tech = HTTP, REST
    desc = Load frontend, API calls
front -> google
    tech = HTTP, REST
    desc = Authenticate with Google

back -> github
    tech = Git SSH
    desc = Manage data in repositories

usr -> front
    desc = Write Insight code, work
        with Archinsight
usr -> github
    desc = Work with repositories,
        review PR's
```

And result is:<br />
<img src="https://github.com/lonely-lockley/archinsight/blob/master/.wiki/archinsight_context.png" alt="Photo album L1" width="700" />

### Container
Container level (L2) is focused on a system's internal structure. This is a place to describe all internal and external services, storages and their ways of communication. In Insight language container level uses following entities to describe internal and external elements of an architecture:
* **service** - a service in a described system
* (**ext** | **external**) **service** - a service or system that can be considered as external to a described system
* **storage** - a storage used by a service
* (**ext** | **external**) **storage** - a storage that can be considered as external to a described system
* **module** - a way to make a logical group of entities

Container level entities have name, technology (tech) and description (desc) attributes. 
For **storage** any single attribute required: it must have at least name, technology or description defined.
For other entities a **name** attribute is required, other ones are optional.

**Modules** cannot be linked.

Example photo album app can be described in this way:
```
container archinsight

service front
    name = Frontend
    tech = Monako, React

service editor
    name = Editor-UI
    tech = Nginx, Javascript, ??
    desc = Serves application frontend
        logic and static data

@attribute(width=15)
service bff
    name = BFF
    tech = NodeJs
    desc = Center point for all API requests. Checks authorization
        and authentication, orchestrates backend API calls

service compiler
    name = Compiler
    tech = Java, Micronaut
    desc = Translates Insight sources
        into Java language and performs
        compilation for integrity checks.
        If everything's okay, generates
        DOT schema definition for `Renderer`
        -
        In future, subject to be replaced by
        `linker` service. Aim - is to get
        rid of Java stage and perform
        checks with own logic

service renderer
    name = Renderer
    tech = Java, Micronaut
    desc = Renders DOT schema definitions
        to various formats:
        - SVG
        - PNG
        ---
        Subj to be removed when we'll be ready
        to move to client side rendering with
        D3 and WASM
        https://github.com/magjac/d3-graphviz

@attribute(width=5)
service repository
    name = Repository
    tech = Java, Micronaut, Git-SCM
    desc = Runs all Git operations with repositories:
        - on project open clones repository into temporary directory
        - switches to user's branch
        - returns project structure
        - performs CRUD operations for files and directories in a project

service profile
    name = Profile
    tech = TDB ???
    desc = Stores user profile information,
        SSH keys, project Git links, etc
storage profile_store
    tech = Postgres
profile -> profile_store

ext service google
    name = Google ID
    desc = Oauth 2.0 provider

ext service github
    name = Github
    desc = Git storage for
        project files, PR and
        user management

module docker contains bff, editor, compiler, renderer, repository, profile, profile_store
    name = Docker

bff -> compiler
    tech = HTTP, REST
bff -> renderer
    tech = HTTP, REST
bff -> repository
    tech = HTTP, REST
bff -> profile
    tech = HTTP, REST
bff -> google
    tech = HTTP
    desc = Get public certs in PEM format to
        verivy token integrity
        https://www.googleapis.com/oauth2/v1/certs

front -> bff
    tech = HTTP, REST
    desc = API calls
front -> editor
    tech = HTTP, REST
    desc = Load frontend
front -> google
    tech = HTTP, REST
    desc = Authenticate with Google

repository -> github
    tech = Git SSH
    desc = Manage data in repositories
```

And result is:<br />
<img src="https://github.com/lonely-lockley/archinsight/blob/master/.wiki/archinsight_container.png" alt="Photo album L2" width="700" />

## Additional information
* [Graphviz](https://graphviz.org/)
* [DOT language](https://graphviz.org/doc/info/lang.html)
* [C4 Model](https://c4model.com/)
* [DSL](https://en.wikipedia.org/wiki/Domain-specific_language)

[back to the first page](index.md)