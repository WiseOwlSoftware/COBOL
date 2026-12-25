      *>--- conformance-case
      *> id: item-of-an-index-group-control
      *> rules: [SR-13.16.3-8, 2014-SR-13.16.2-8, 2002-SR-13.14.2-8,
      *>    1985-SR-VI.5.3.3-3, 1985-SR-VI.5.9.3-5,
      *>    1985-SR-VI.5.14.3-6, SR-13.16.3-24, 2014-SR-13.16.2-24,
      *>    2002-SR-13.14.2-22, SR-13.18.60.3-11,
      *>    2014-SR-13.18.60.2-11, 1985-GR-VI.5.3.4-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of picture-on-an-item-of-an-index-group, of
      *> condition-name-on-an-item-of-an-index-group and of
      *> pb5189-sync-inherited-index-item-1985: J is an index data item
      *> by the USAGE clause of its group and has no clause that the
      *> rules forbid there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE INDEX.
           05  J.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
