*>--- conformance-case
*> id: any-length-bad-picture-ok
*> rules: [SR-13.18.2.3-1, 2014-SR-13.18.2.2-1,
*>    2002-SR-13.16.2.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of any-length-bad-picture: the same program without
      *> the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNBPP9ALK.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNBPCP9ALK.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X ANY LENGTH.
PROCEDURE DIVISION USING L.
M.
    EXIT PROGRAM.
END PROGRAM ALNBPCP9ALK.
END PROGRAM ALNBPP9ALK.
