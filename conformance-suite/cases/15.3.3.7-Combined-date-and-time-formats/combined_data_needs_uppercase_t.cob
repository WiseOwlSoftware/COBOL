      *>--- conformance-case
      *> id: combined_data_needs_uppercase_t
      *> rules: [GR-15.3.3.7-p4, 2014-GR-15.3.1.3-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3.3.7 p4 (GR-15.3.3.7-p4): "The
      *> uppercase 'T' character that occurs in both basic and extended
      *> combined and time formats, which serves to separate the date
      *> format portion from the time format portion, appears in the
      *> data associated with the format."
      *> Data with a space or a lowercase t where the format has T is
      *> rejected, in the basic form and in the extended one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" "19950215 123456")
           DISPLAY R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" "19950215t123456")
           DISPLAY R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME
               ("YYYY-MM-DDThh:mm:ss" "1995-02-15t12:34:56")
           DISPLAY R
           STOP RUN.
