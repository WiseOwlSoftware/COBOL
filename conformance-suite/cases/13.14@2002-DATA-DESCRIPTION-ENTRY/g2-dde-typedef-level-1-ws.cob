      *>--- conformance-case
      *> id: g2-dde-typedef-level-1-ws
      *> rules: [2002-SR-13.14.2-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Derived from g2-dde-typedef-level-1: its entries and
      *> statements, its record in WORKING-STORAGE in place of a
      *> COMMUNICATION SECTION. The rules it names are the clauses' own
      *> and the record's section is incidental to them; the
      *> communications facility is an optional element (§2002:A), so
      *> this twin is the portable test. Where the notes below speak of
      *> the CD entry, read the record in WORKING-STORAGE.
      *> §2002:13.14.2 SR14 - "The TYPEDEF clause may be specified only
      *> in a data description entry whose level-number is 1 and for
      *> which the data-name format of the entry-name clause is
      *> specified." The granted form, a level 1 named TYPEDEF, is
      *> written and used by TYPE in working storage and in a record
      *> after a CD. Refusing the type declaration fails the compile;
      *> a wrong type (not PIC X(3)) shows as wrong truncation below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE08W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T3 IS TYPEDEF PIC X(3).
       01  V1 TYPE T3.
       01  CREC.
           05 CT TYPE T3.
           05 F PIC X(84).
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO V1
           MOVE "XYZW" TO CT
           DISPLAY "V1=[" V1 "] CT=[" CT "]"
           STOP RUN.
