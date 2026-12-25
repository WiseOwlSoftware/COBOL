*>--- conformance-case
*> id: pb488-cond-var-after-constant-entry
*> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb488-cond-var-after-constant-entry-ok
*> source-format: free
*>---
*> §2023:13.16.3 SR24 (§2014:13.16.2 SR24, §2002:13.14.2 SR22): "The condition-name entries for a particular
*> conditional variable shall immediately follow the entry describing the item with which the condition-name is
*> associated." A constant entry (13.10) describes no data item, so the level 88 entry after one follows no entry
*> describing an item. kb/Work PB488: a reader that steps over the constant entry associates ORPHAN with A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-AFTER-CONSTANT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "AB".
       01 K CONSTANT AS 3.
       88 ORPHAN VALUE "AB".  *> <<
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
