*>--- conformance-case
*> id: sign_clause_every_form
*> rules: [FMT-13.18.52.2, 2002-FMT-13.16.50.1, 2014-FMT-13.18.52.1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> [ SIGN IS ] { LEADING | TRAILING } [ SEPARATE CHARACTER ]: the word
*> SIGN absent and present, IS and CHARACTER absent and present. GR6:
*> a separate sign is + or -, first or last. The items without SEPARATE
*> take 2 bytes (GR5 a) and give their value back.
identification division. program-id. SIGNFM.
data division. working-storage section.
01 r1. 05 a pic s99 leading separate.
 05 b pic s99 trailing separate character.
 05 c pic s99 sign leading separate character.
 05 d pic s99 sign is trailing separate.
 05 e pic s99 sign is leading separate character.
01 r2. 05 f pic s99 leading.
 05 g pic s99 trailing.
 05 h pic s99 sign leading.
 05 i pic s99 sign is trailing.
procedure division.
p1. move 12 to a. move -34 to b. move -56 to c. move 78 to d. move -90 to e.
 display "[" r1 "]". move -1 to f g h i. add 1 to f g.
 if f = 0 and g = 0 and h = -1 and i = -1 display "values".
 if function byte-length(r2) = 8 display "8 bytes". stop run.
