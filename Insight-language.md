# Description

Insight language is a DSL (Domain Specific Language) to translate C4 Model description into DOT language, that can be rendered by Graphviz. At this point, Insight supports only the first two levels of C4.

## Abstract
The following is an abstract grammar of Insight language. Keywords are shown in bold and parameter names in italic. Literal characters are given in single quotes. Parentheses ( and ) indicate a one-of selector. Square brackets [ and ] enclose optional items. Vertical bars | separate alternatives. Curving arrow symbol means new line `↪` and arrow `→` means a single TAB character or four whitespaces.

|||
|---|---|
| level | (**context \| container**) ID `↪` _definitions_ |
| context _definitions_ | [**ext \| external**] **system** ID `↪` _params_ |
||**person** ID `↪` _params_ |
|| ID '->' ID `↪` _params_ |
|| ID '~>' ID `↪` _params_ |
| container _definitions_ | [(**ext \| external**)] **service** ID `↪` _params_ |
|| [(**ext \| external**)] **storage** ID `↪` _params_ |
|| ID '->' ID `↪` _params_ |
|| ID '~>' ID `↪` _params_ |
|| **module** ID **contains** _list_ |
| _list_ | ID [','] [_list_] |
| _params_ | _param_ `↪` [_params_] |
| _param_ | `→` (**name** \| **tech** \| **technology** \| **desc** \| **description** ) '=' _string literal_ |
| _string literal_ | text [`↪` `→` `→` text]|

## Keywords
The keywords **context**, **container**, **ext**, **external**, **person**, **service**, **storage**, **name**, **tech**, **technology**, **desc**, **description**, **module** and **contains** are case sensitive.

## Identifiers
_ID_ is a unique element identifier and should match following criteria:
* Start with a lower english letter [a-z]
* Followed by zero or more english letters, digits and underscores [a-zA-Z0-9_]*

Identifiers are case sensitive.

## Levels

### Context

### Container

## Links
* [Graphviz](https://graphviz.org/)
* [DOT language](https://graphviz.org/doc/info/lang.html)
* [C4 Model](https://c4model.com/)
* [DSL](https://en.wikipedia.org/wiki/Domain-specific_language)
