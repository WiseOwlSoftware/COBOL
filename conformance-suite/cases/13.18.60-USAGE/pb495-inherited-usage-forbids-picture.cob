*>--- conformance-case
*> id: pb495-inherited-usage-forbids-picture
*> rules: [GR-13.18.60.4-1, 2014-SR-13.16.2-8, 2014-GR-13.18.60.3-1,
*>    SR-13.16.3-8, 2002-SR-13.14.2-8]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "the USAGE clause of the group and the PICTURE clause of its
*>    item are in the source text"}
*> control: pb495-inherited-usage-forbids-picture-ok
*> requires: [A.3-16]
*> source-format: free
*>---
*> §2023:13.16.3 SR8 (§2002:13.14.2 SR8, §2014:13.16.2 SR8): "The PICTURE
*> clause shall not be specified for the subject of a RENAMES clause or for an
*> item whose usage is binary-char, binary-short, binary-long," ...
*> A's usage is binary-long: a USAGE clause written at the group level applies
*> to each elementary item in the group (§2023:13.18.60.4 GR1), so A may not
*> have a PICTURE clause. A compiler that looks for the USAGE clause only in
*> the entry itself accepts the program (kb/Work PB495).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB495B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BINARY-LONG.
   05 A PIC 9(2).  *> <<
PROCEDURE DIVISION.
    DISPLAY "X".
    STOP RUN.
