*>--- conformance-case
*> id: pb303_as_in_contained_program
*> rules: [SR-11.10.3-2, 2014-SR-11.10.2-2, 2002-SR-11.9.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb303_as_in_contained_program-control
*> source-format: free
*>---
*> §2023:11.10.3 SR2 - "Literal-1 shall not be specified in a program that is contained within
*> another program": the contained program PB303INN has the AS phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303OUT.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303INN AS "PB303INX". *> <<
       PROCEDURE DIVISION.
       INNER-P.
           GOBACK.
       END PROGRAM PB303INN.
       END PROGRAM PB303OUT.
