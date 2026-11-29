## A nested mid-byte USAGE BIT group of a published record keeps its image (PB6371)

PB6270 gave every published record struct an `__image`, except a nested USAGE BIT group starting mid-byte, whose emitted
`__TryGet` guarded the byte-granular `Substring` with `__at % 8 == 0`. Its `AsImage` then landed into an all-zero blank and
dropped the FILLER bits. Re-probe on this tree (new test, a record with `LK-S` at bit 3 holding X(2), FILLER(3), Y(2)):
the old emission gave C0 for `LK-S.AsImage()`; the filler bits 101 were lost.

Fix at the one place: for a bit group `PublishedRecordEmitter.Emit` now emits `__r.__image = CobolBits.Pack(CobolBits.ReadWindow(__s, __at, <WidthBits>), <WidthBits>)`,
the group's own bit window packed from bit zero (ceil(bits/8) characters, trailing bits zero), for the root, a byte-aligned
nested group and a mid-byte one alike, so there is no second arm. Golden:
`HostEntryTests.AHost_KeepsTheFillerBitsOfAMidByteNestedBitGroup_AcrossFromImageAndAsImage` (E8, one character; the root
image 1D 3F unchanged). Citations checked: §2023:8.5.1.6.3, §2023:14.2.3 GR8. Targeted run: HostEntryTests 12 passed, 0 failed
(includes the PB6270 bit tests). Sibling sweep: the only other `__at % 8` image guard was this one (`grep "__at % 8"`).
