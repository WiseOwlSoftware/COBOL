      *>--- conformance-case
      *> id: property-on-a-group-item
      *> rules: [SR-13.18.42.3-3, 2014-SR-13.18.42.2-3,
      *>    2002-SR-13.16.40.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property_on_an_elementary_item
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR3: "The PROPERTY clause may be specified
      *> only for an elementary item whose name does not require
      *> qualification for uniqueness of reference."
      *> The subject of the PROPERTY clause is a group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5M101.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5M101.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5P001.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G PROPERTY.
           05  X PIC X.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C5P001.
