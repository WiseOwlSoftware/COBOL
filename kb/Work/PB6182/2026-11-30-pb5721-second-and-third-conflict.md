**2026-11-30, a later finding on this note, from the PB5721 report (E:/COBOL-coord/scratch/reports/w20262141h-PB5721-report.md, Finisher second conflict, Lead; Third conflict).**

PB5721 (merged as PR #2190) hit this mechanism twice more. On 2026-11-24 main's PB5715, PB5712, PB5614, PB5714, PB5611, PB5742, PB5709 and PB5705 took
DialectBehavior values 62-69 and VCR rows 7.118-7.125 where the branch held the next free ones; the branch moved to 70/7.126 and 71/7.127. On
2026-11-29 main's PB5725, PB5706, PB5707, PB5753 and PB5708 took 70-74 and 7.126-7.130; the branch moved to 75/7.131 and 76/7.132. Each time the files
in conflict were DialectBehavior.cs, VERSION_CHANGE_REFERENCE.md, the 2002 lineage screen and its triggers, PublicAPI.Unshipped.txt and
compiler-facts.json, and each cost a finisher plus a re-gate. The finisher's proposal: allocate the enum value and VCR row centrally at dispatch, as
`alloc.py` does for diagnostic codes (`make_dispatch_specs.py` would reserve them for a group that adds a DialectBehavior). Add these two
conflicts to the evidence count here.
