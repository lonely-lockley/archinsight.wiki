# Description

Insight language is a DSL (Domain Specific Language) designed to simplify C4 Model description and be easily translated into DOT representation, that can be rendered by Graphviz. At this point, Insight supports only the first two levels of C4.

## Abstract Grammar
The following is an abstract grammar of Insight language. Keywords are shown in bold and parameter names in italic. Parentheses ( and ) indicate grouping when needed. Square brackets [ and ] enclose optional items. Vertical bars | separate alternatives. Curving arrow symbol means new line `↪` and arrow `→` means four whitespaces indentation.

|                         |                                                                       |                                                                                                               |
|-------------------------|-----------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------|
| level                   | _keyword_ ID                                                          |                                                                                                               |
|                         |                                                                       | **context** ID `↪` context _definitions_                                                                      |                                                                       |
|                         |                                                                       | **container** ID `↪` container _definitions_                                                                  |                                                                       |
| context _definitions_   | [_comment_ `↪`] [_annotation_ `↪`] [_modifier_] _keyword_ ID [_note_] |                                                                                                               |
|                         |                                                                       | **boundary** ID [`↪` `→` _attributes_] [`↪` `→` context _definitions_]                                        |                                                                       | 
|                         |                                                                       | [**ext** \| **external**] **system** ID [`↪` `→` _attributes_] [`↪` `→` _links_]  [`↪` context definitions]   |                                                                       |
|                         |                                                                       | (**person** \| **user**) ID [`↪` `→` _attributes_] [`↪` `→` _links_] [`↪` context definitions]                |
| container _definitions_ | [_comment_ `↪`] [_annotation_ `↪`] [_modifier_] _keyword_ ID [_note_] |                                                                                                               |
|                         |                                                                       | **boundary** ID [`↪` `→` _attributes_] [`↪` `→` container _definitions_]                                      | 
|                         |                                                                       | [**ext** \| **external**] **service** ID [`↪` `→` _attributes_] [`↪` `→` _links_] [`↪` container definitions] |
|                         |                                                                       | [**ext** \| **external**] **storage** ID [`↪` `→` _attributes_] [`↪` `→` _links_] [`↪` container definitions] |
| _links_                 | _keyword_:                                                            |                                                                                                               |
|                         |                                                                       | **links**: `↪` `→` _link_                                                                                     |
| _link_                  | _keyword_ ID                                                          |                                                                                                               |
|                         |                                                                       | **->** ID [`↪` `→` _attributes_]                                                                              |
|                         |                                                                       | **~>** ID [`↪` `→` _attributes_]                                                                              |
| _attributes_            | _key_ = _value_                                                       |                                                                                                               |
| _key_                   | _keyword_                                                             |                                                                                                               |
|                         |                                                                       | **name**                                                                                                      |
|                         |                                                                       | (**tech** \| **technology**)                                                                                  |
|                         |                                                                       | (**desc** \| **description**)                                                                                 |
| _value_                 | arbitrary text                                                        |                                                                                                               |
|                         |                                                                       | text [`↪` `→` text]                                                                                           |
| _annotation_            | @_keyword_                                                            |                                                                                                               |
|                         |                                                                       | @**attribute**(_string_)                                                                                      |
|                         |                                                                       | @**planned**                                                                                                  |
|                         |                                                                       | @**deprecated**                                                                                               |
| _string_                | arbitrary text                                                        |                                                                                                               |
|                         |                                                                       | text                                                                                                          |
| _note_                  | # arbitrary text                                                      |                                                                                                               |
|                         |                                                                       | # text                                                                                                        |
| _comment_               | # arbitrary text                                                      |                                                                                                               |
|                         |                                                                       | # text                                                                                                        |

## Keywords
The keywords **context**, **container**, **ext**, **external**, **person**, **user**, **service**, **storage**, **name**, **tech**, **technology**, **desc**, **description** and **boundary** are case sensitive.

## Identifiers
_ID_ is a unique element identifier and should match following criteria:
* Start with a lower english letter [a-z]
* Followed by zero or more english letters, digits and underscores [a-zA-Z0-9_]*

Identifiers are case sensitive. Insight language allows forward references.

## Comments
Comments are allowed on blank lines only. Comments must respect source code indentation. Insight language supports comments starting with single sharp symbol: #.

Example:
```
context comments

# A comment
system one  # Not a comment
    name = The first system ## Not a comment

boundary box

    # A comment
    system two
        name = The second system
```

## Notes
Special case of inline comments which may be placed only on declaration lines. In rendering phase such comments will be rendered as notes connected with the object
declared on the line
Example:
```
context notes

# Not a note
system one  # Note
    name = The first system ## Not a note

boundary box

    # Not a note
    system two # Note
        name = The second system
```

<img src="https://github.com/lonely-lockley/archinsight/blob/master/.wiki/insight_notes.png" alt="Insight notes" width="700" />

## String literals
String literals are used to set a value to an attribute. This an arbitrary text: single or multiline. Text in b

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
Links always connect a current object with another one. If nonexistent _ID_ referenced with link operator, a compiler exception will be thrown.
There may be more, then a single link between two _IDs_.

Example:
```
context links

system source
    name = Source system
    links:
        -> target
            tech = HTTP, REST
            desc = A synchronous request from source to target
system target
    name = Target system
    links:
        ~> source
            tech = Kafka, JSON
            desc = An asynchronous response from target to source
```

## Boundaries
A Boundary element is used to group elements into some logical structure. Boundaries have **name**, **technology** (**tech**) and **description** (**desc**) attributes - all of them are optional.
Boundaries cannot be linked to an element or another boundary.

Example
```
container modules

service front
    name = Frontend
    links:
        -> first
        -> second

boundary back
    name = Backend

    service first
        name = First
    
    service second
        name = Second
```

## Annotations
Annotation is a special directive for Archinsight. It's declaration always starts with a `@` symbol, followed by annotation name and zero or more parameters in parentheses. Different parameters are separated by a comma.
At this point three annotation types are supported:
- @attribute
- @planned
- @deprecated

### @attribute
An `@attribute` annotation can be used on **system**, **service**, **storage**, **user** (**person**) and Link elements. This allows a user to add or override element properties directly in Graphviz. Using properties is sometimes needed to improve schema presentation.

### @planned
This annotation does not have parameters and should be used as a marker that some element or link does not exist and will be implemented in the future.
Applied to **system**, **service**, **storage**, **user** (**person**) and Link elements.

### @deprecated
This annotation does not have parameters and should be used as a marker that some element or link should not be used any more and may be removed in the future.
Applied to **system**, **service**, **storage**, **user** (**person**) and Link elements.

Any Graphviz node or link attribute supported.

Example:
```
context annotations

@planned
system source
    name = Source system
    links:
        @attribute(style=dotted,arrowhead=diamond)
        -> target
            tech = HTTP, REST

system target
    name = Target system
    links:
        @deprecated
        ~> source
            tech = Kafka, JSON
```

<img src="https://github.com/lonely-lockley/archinsight/blob/master/.wiki/insight_annotations.png" alt="Insight annotations" width="400" />

## Levels

Each Insight definition must start with a keyword defining a C4 level: **context** or **container** followed by a project identifier.

### Context
Context level (L1) describes a system and how it communicates with external world. Besides that, L1 defines actors interacting with a system. 
In Insight language context level uses following entities to describe internal and external elements of an architecture:
* **system** - a current system that is going to be described
* (**ext** | **external**) **system** - a system that can be considered as external to a described one
* (**person** | **user**) - an actor interacting with a system
* **boundary** - a group of actors or systems

Context level entities have name, technology (tech) and description (desc) attributes. A **name** attribute is required, other ones are optional.

Archinsight context (in it`s future state) may be described in this way:
```
context archinsight

person usr
    name = User
    links:
        -> front
            desc = Write Insight code, work
                with Archinsight
        -> github
            desc = Work with repositories,
                review PR's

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
    links:
        -> back
            tech = HTTP, REST
            desc = Load frontend, API calls
        -> google
            tech = HTTP, REST
            desc = Authenticate with Google

@attribute(width=3)
system back
    name = Archinsight Backend
    desc = Works with user profile,
        translate and check Insight code
        to DOT markup, work with Git
        repositories
    links:
        -> google
            tech = HTTP
            desc = Get public certs in PEM format to
                verify token integrity
                https://www.googleapis.com/oauth2/v1/certs
        -> github
            tech = Git SSH
            desc = Manage data in repositories

ext system google
    name = Google ID
    desc = Oauth 2.0 provider
```

And result is:<br />
<img src="https://github.com/lonely-lockley/archinsight/blob/master/.wiki/archinsight_context.png" alt="Archinsight context" width="700" />

### Container
Container level (L2) is focused on a system's internal structure. This is a place to describe all internal services, their integration with external objects and means of communication.
In Insight language container level uses following entities to describe elements of an architecture:
* **service** - a service in a described system
* (**ext** | **external**) **service** - a service or system that can be considered as external to a described system
* **storage** - a storage used by a service
* (**ext** | **external**) **storage** - a storage that can be considered as external to a described system
* **boundary** - a group of services or storages

Container level entities have name, technology (tech) and description (desc) attributes.
For **storage** any single attribute required: it must have at least name, technology or description defined.
For other entities a **name** attribute is required, other ones are optional.

An example photo album app can be described in this way:
```
container archinsight

boundary editor
    name = Editor-UI

    service editor_front
        name = Frontend
        tech = Typescript, Monako, Vaadin
        links:
            -> editor_back
                tech = HTTP, REST
                desc = Load frontend

    service editor_back
        name = Editor-UI
        tech = Java, Vaadin
        desc = Serves application frontend
            logic and static data
        links:
            -> translator
                tech = HTTP, REST
            -> renderer
                tech = HTTP, REST
            -> repository
                tech = HTTP, REST
            -> profile
                tech = HTTP, REST
            -> google
                tech = HTTP
                desc = Get public certs in PEM format to
                    verivy token integrity
                    https://www.googleapis.com/oauth2/v1/certs

service translator
    name = Translator
    tech = Java, Micronaut
    desc = Translates Insight sources
        into Java language and performs
        linkage for integrity checks.
        If everything's okay, generates
        DOT schema definition for `Renderer`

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

@planned
storage repository_store
    tech = Postgres

@attribute(width=5)
@planned
service repository
    name = Repository
    tech = Java, Micronaut, Git-SCM
    desc = Runs all Git operations with repositories:
        - on project open clones repository into temporary directory
        - switches to user's branch
        - returns project structure
        - performs CRUD operations for files and directories in a project
    links:
        @planned
        -> github
            tech = Git SSH
            desc = Manage data in repositories
        @planned
        -> repository_store

storage profile_store
    tech = Postgres

service profile
    name = Profile
    tech = Java, Micronaut
    desc = Stores user profile information,
        SSH keys, project Git links, etc
    links:
        -> profile_store
        -> google
            tech = HTTP, REST
            desc = Authenticate with Google

ext service google
    name = Google ID
    desc = Oauth 2.0 provider

ext service github
    name = Github
    desc = Git storage for
        project files, PR and
        user management
```

And result is:<br />
<img src="https://github.com/lonely-lockley/archinsight/blob/master/.wiki/archinsight_container.png" alt="Photo album L2" width="1000" />

## Additional information
* [Graphviz](https://graphviz.org/)
* [DOT language](https://graphviz.org/doc/info/lang.html)
* [C4 Model](https://c4model.com/)
* [DSL](https://en.wikipedia.org/wiki/Domain-specific_language)
