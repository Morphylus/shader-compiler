# Grammar definition
program ::= {statement}
statement ::= "let" ident "=" expression nl
    | red "=" expression nl
    | green "=" expression nl
    | blue "=" expression nl
    | alpha "=" expression nl
expression ::= term {("-" | "+") term}
term ::= unary {("/" | "*") unary}
unary ::= ["+" | "-"] primary
primary ::= number | ident
red ::= 'r'
green ::= 'g'
blue ::= 'b'
alpha ::= 'a'
nl ::= '\n'+

# Example programs
```
let test = 0.8
r = test
g = test * test
b = test + test * 0.1
a = test / test
```
