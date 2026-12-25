*>--- conformance-case
*> id: pb980-inspect-national-mix
*> rules: [2002-SR-14.8.21.2-4, 2014-SR-14.9.21.2-4, SR-14.9.22.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb980-inspect-national-mix-control
*> source-format: free
*>---
*> §2023:14.9.22.3 SR4 (§2002:14.8.21.2 SR4, §2014:14.9.21.2
*> SR4): "If any of identifier-1, identifier-3, [...] literal-1,
*> literal-2, literal-3, literal-4, or literal-5 references an
*> elementary data item or literal of class boolean or national,
*> then all shall reference a data item or literal of class
*> boolean or national, respectively." Literal-3 is a national
*> literal; identifier-1 and literal-1 are alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB980NEGI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XS  PIC X(4) VALUE "AB,C".
       PROCEDURE DIVISION.
           INSPECT XS REPLACING ALL "," BY N";"  *> <<
           DISPLAY "XS=[" XS "]"
           STOP RUN.
