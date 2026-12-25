*>--- conformance-case
*> id: pb4298-floating-debugging-at-2014
*> rules: [2014-SR-6.2.2-p1, SR-6.2.3.1-p1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb4298-floating-debugging-at-2014-control
*> source-format: free
*>---
*> §2014:6.2.2 (§2023:6.2.3.1): "The following COBOL character-strings
*> are floating indicators": the comment indicator, the compiler
*> directive indicator and the literal continuation indicators. The
*> debugging indicator >>D of §2002:6.1.2 is not among them, and D is
*> no compiler-directive word (§2014:8.12, §2023:8.12).
*> Fails if the marked line is still taken in silence as a debugging
*> line.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4298B14.
PROCEDURE DIVISION.
P1.
    DISPLAY "A".
>>D DISPLAY "DEBUG". *> <<
    DISPLAY "B".
    STOP RUN.
