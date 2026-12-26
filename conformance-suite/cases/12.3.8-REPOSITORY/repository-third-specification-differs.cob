*>--- conformance-case
*> id: repository-third-specification-differs
*> rules: [SR-12.3.8.3-1, 2014-SR-12.3.7.2-1, 2002-SR-12.2.7.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: repository-third-specification-differs-control
*> source-format: free
*>---
*> §2023:12.3.8.3 SR1 (§2014:12.3.7.2 SR1, §2002:12.2.7.2 SR1): if a program-prototype-name "is specified more than once in the
*> REPOSITORY paragraph, all the specifications for that name shall be identical."
*> P7ERPA is specified three times: the first two specifications are identical, the third has a literal. A compiler that compares the
*> second specification with the first and does not compare a name again once it is repeated accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ERPA AS "P7ERPA".
PROCEDURE DIVISION.
MAIN-P.
    GOBACK.
END PROGRAM P7ERPA.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ERPB AS "P7ERPB".
PROCEDURE DIVISION.
MAIN-P.
    GOBACK.
END PROGRAM P7ERPB.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ERPM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM P7ERPA
    PROGRAM P7ERPA
    PROGRAM P7ERPA AS "P7ERPB". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
END PROGRAM P7ERPM.
