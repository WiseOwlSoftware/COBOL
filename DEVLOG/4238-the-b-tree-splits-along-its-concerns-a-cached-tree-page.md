## Entry 4238 — 2026-12-01 09:09 PST — The B+ tree splits along its concerns, a cached tree page keeps its decoded node, and the file lock's protocol is written once

Wave 20262249 group E (kb/Work PB1754's fix lane) held five R2 notes over the file-control binder and the runtime's I/O layer:
PB6470, PB6520, PB6545, PB6546 and PB6551. This branch lands PB6545 and PB6551, the two on the keyed store's tree, and PB6546, the
file lock between run units; the other two are returned SPLIT (below).

**PB6545 (extract).** `BTree` was one 1 101-line type over two partials doing five jobs, with a second operating mode (the
RESIDENT ledger tree) chosen by a `_resident` flag and four methods that threw when called in the wrong mode. It is now the
abstract EDIT ENGINE (path copy, split, rebalance, root, flush, discard, `TryGet`, the cursor entry points), and the one thing the
two arrangements differ in is `BTree.Retained`, the reference a flush leaves to a written node: `PagedTree` keeps the page and
adopts a root, `ResidentTree` keeps the node and owns `Empty`, `Load`, `Fork`, `Pages` and `Entries`. The flag, the wrong-mode
throws and Fork's guard are gone. The page codec is `BTreeNodeCodec`; `BTreeNode`, `BTreeSlot` and `BTreeChild` are their own
files; the leaf values and overflow chains are `ValueStore`; the binary search and its probes `KeySearch`; `TornPage`,
`SeekRelation` and `IPageSink` have their own files. `BTreeCursor` is a top-level type over the tree's internal view
(`ViewRoot`, `Order`, `Version`, `Load`, `ValueOf`) instead of the tree's private fields. Every caller changed in the change;
`FrameDecoderDriftTests`' page-layout home follows the decoder.

**PB6551 (unify).** Every node visit re-decoded a whole 4 096-byte page into a fresh buffer, lists and one array per key,
although the page sat in the page cache. A walk now asks the store for a node (`PagedFile.ReadNode`): the first read through a
stamp decodes the page once into the cache entry beside its bytes (`CachedPage.Node`), and later reads through the same stamp
are served that node. A node that carries a page is never changed (an edit copies; the resident load now copies before linking
children), and the node leaves with its bytes: rewritten, evicted, or dropped at an adoption. Witness:
`BTreeShapeTests.A_warm_read_of_a_tree_page_is_served_the_node_the_first_read_decoded` (same instance warm, zero bytes over a
hundred warm reads, a fresh node cold and after a rewrite). The store population took 42 s against 69 s before.

**PB6546 (unify).** The §2023:9.1.15 file lock's protocol (publish first, test the others, keep or give back, an exhausted
publication still refused by a holder it can see, every host failure Unavailable) was written three times, once per host,
and its four fixes (PB3483, PB3499, PB3518, PB3632) applied to each by hand. It is now `ColumnLockProtocol.Establish`, the
one implementation of `IColumnLockHost.Establish`; the Linux, lock-file and Windows hosts each supply only a `ColumnRequest`
(publish, others hold, keep, abandon). The seam `RunUnitFileLock` and the tests' host wrappers use is unchanged. The exception
mapping now wraps every step of every host (two hosts mapped only their open); no outcome changes, because their primitives
after the open are P/Invoke status codes that throw none of the mapped exceptions. `ColumnLockProtocolTests` holds every arm
once (16 cases).

**Not landed, returned SPLIT.** PB6470 (the file-control binder's four extractions) and PB6520 (the host-file layer's split)
move members that stored 1985 code reads name: about 185 reads for the binder's partials and 35 for `FileSupport.cs` and
`FileStatus.cs`, each owed a reader-and-refuter re-read before `code_read_landing.py` admits the move. The report carries
each one's measured cost and design.

**Tests.** `dotnet test` over the store population (`.Store.`, the indexed and relative engines, the MCS store, the keyed
store's drift tests, the architecture tests): Passed 1 246, Failed 0. `BTreeShapeTests`: Passed 18. The lock population
(`ColumnLockProtocolTests`, the three hosts' drift tests, `RunUnitFileLock*`, region locks, cross-run-unit, commit and
rollback): Passed 2 608, Failed 0.

