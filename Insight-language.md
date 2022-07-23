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

## Levels

Each Insight definition must start with a keyword defining a C4 level: **context** or **container** followed by a project identifier.

### Context
Context level (L1) describes a system and how it communicates with external world. Besides that, L1 defines person actors interacting with a system. In Insight language context level uses following entities to describe internal and external elements of an architecture:
* **system** - a current system that is going to be described
* (**ext** | **external**) **system** - a system that can be considered as external to a described one
* (**person** | **user**) - an actor interacting with a system

Context level entities have name, technology (tech) and description (desc) attributes. A **name** attribute is required, other ones are optional.

Example photo album app can be described in this way:
```
context album

person visitor
    name = An arbitrary user

system album
    name = Photo album
    tech = Java, Spring boot
    desc = A simple photo album to share own photos

ext system object_storage
    name = Amazon S3
    desc = Used to store photos

ext system auth_provider
    name = Google auth
    desc = An openid provider

visitor -> album
    tech = Http, REST
    desc = Authenticates with Auth provider and 
        get full access to store and view own photos
album -> object_storage
    tech = Http, REST
    desc = Store and retrieve photos
album -> auth_provider
    tech = Http, REST
    desc = Verify auth
visitor -> auth_provider
    tech = Http, REST
    desc = Authenticate with credentials
```

And result is:<br />
<img src="https://github.com/lonely-lockley/archinsight/blob/master/.wiki/context_example.png" alt="Photo album L1" width="700" />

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
```

And result is:<br />
<img src="https://github.com/lonely-lockley/archinsight/blob/master/.wiki/container_example.png" alt="Photo album L2" width="700" />

## Additional information
* [Graphviz](https://graphviz.org/)
* [DOT language](https://graphviz.org/doc/info/lang.html)
* [C4 Model](https://c4model.com/)
* [DSL](https://en.wikipedia.org/wiki/Domain-specific_language)
