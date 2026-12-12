*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: cc_in_copy
*> rules: []
*> accept: [2023]
*> files: [cc_in_copy_data.cpy]
*> portable: unverified
*> main: yes
*>---
       >>DEFINE XMODE AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCICOPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY cc_in_copy_data.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W-VAL.
           STOP RUN.
