*>--- conformance-case
*> id: pb495-inherited-usage-forbids-picture
*> rules: [GR-13.18.60.4-1, 2014-SR-13.16.2-8, 2014-GR-13.18.60.3-1, SR-13.16.3-8, 2002-SR-13.14.2-8,
*>    2002-GR-13.16.58.3-1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the entry of A breaks SR8 of the data description entry once the
*>    usage of its group applies to it"}
*> control: pb495-inherited-usage-forbids-picture-control
*> requires: [A.3-16]
*> source-format: free
*>---
*> §2023:13.16.3 SR8 (§2014:13.16.2 SR8, §2002:13.14.2 SR8): the PICTURE clause shall not be specified "for an item
*> whose usage is" BINARY-LONG. §2023:13.18.60.4 GR1 (§2014:13.18.60.3, §2002:13.16.58.3): the USAGE clause of a group
*> "applies only to each elementary item in the group", so A is of that usage (kb/Work PB495). Fails if only a USAGE
*> clause of the entry itself is looked for.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB495B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BINARY-LONG.
   05 A PIC 9(2).  *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
