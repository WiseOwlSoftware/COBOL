*>--- conformance-case
*> id: value-on-item-of-index-type
*> rules: [SR-13.16.3-10, 2002-SR-13.14.2-10, 2014-SR-13.16.2-10]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: value-on-item-of-index-type-ok
*> source-format: free
*>---
*> §2002:13.14.2 SR10 (§2014:13.16.2 SR10 the same, §2023:13.16.3 SR10 with message-tag): "The VALUE clause shall not
*> be specified for data items of class index, object, or pointer." V is of class index by its type
*> (§2023:13.18.57.4 GR1), and its entry has a VALUE clause. Fails if only a USAGE clause of the entry itself is
*> looked for.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALTYP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TI TYPEDEF USAGE INDEX.
01 V TYPE TI VALUE 1.  *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
