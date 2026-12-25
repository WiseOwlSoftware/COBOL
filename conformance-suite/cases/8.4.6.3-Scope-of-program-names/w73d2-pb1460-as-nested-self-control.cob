*>--- conformance-case
*> id: w73d2-pb1460-as-nested-self-control
*> rules: [SR-8.4.6.3-2, 2014-SR-8.4.5.2-2, 2002-SR-8.4.5.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> w73d2-pb1460-as-nested-self:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N2-C.
       PROCEDURE DIVISION.
           CALL "W73N2Q" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73N2Q IS COMMON PROGRAM.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM W73N2Q.
       END PROGRAM W73N2-C.
