# The NIST COBOL 85 test suite

The programs in `programs/`, the text in `copylib/` and the archive `newcob.zip` are the COBOL 85 Compiler Validation System
(CCVS85), version 4.2, of the **National Institute of Standards and Technology** (NIST), United States Department of
Commerce. We acknowledge NIST as their source. The programs also name the Federal Compiler Testing Center and the
Federal Software Testing Center of the United States government and the National Computing Centre Ltd (NCC), Manchester,
United Kingdom, whose work the suite contains.

**Terms.** These files are not covered by the Apache License of this repository, and Wise Owl Software claims no right in
them. The archive holds no license text. NIST's general statement on the software it develops
(https://www.nist.gov/open/license) says that such software is not subject to copyright protection within the United
States, permits its use, copying, change and distribution, and asks that NIST is acknowledged and that changes are
marked. The headings the programs print ("COPYRIGHT 1985", "COPY - NOT FOR DISTRIBUTION") are part of the original text
and are left as they are. The files are provided as they are, without warranty of any kind.

**No endorsement.** NIST does not endorse or certify Wise Owl COBOL. The suite's results here are our own and are no
validation by NIST or any other body.

**What we changed.** We have made no change to the text in the archive. The other files are that text, one file per program or library text, with these changes:

- a line `END PROGRAM` where programs of the archive stand together in one file;
- `IX110A` (also in the file `IX109A.cob`): one added data item, `STATUS-TEST-10`;
- `IF117A`: a space moved in the COMPUTE statement of `F-LOG10-TEST-22`.

The expected results (`valid/`, `valid-editions/`, `valid-files/`), the crosswalk and the lists beside them are our own work.
