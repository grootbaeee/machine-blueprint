# Where the test data comes from

No fixture is a complete recording of one real computer. Real rows were combined with rows built by hand in the form Microsoft documents. The expected files were made by the collector itself and then read through by hand, so they protect against later changes; they do not prove that a real PC gives the same.

- ryzen-desktop: real parts are the names of maker, board, processor (cores, threads, cache, speed), the RAM rows, and the two SATA drives, from github.com/amidaware/tacticalrmm, api/tacticalrmm/tacticalrmm/test_data/wmi3.json. Two of the four RAM sticks were removed. By hand: graphics card, NVMe drive, network, BIOS, slot count and the whole PCIe tree.
- laptop-two-gpus: real parts are the link values of the MX450 (now 3 x4, max 4 x16), the names of the two root ports, and the drive type with its link, from github.com/TriptoAfsin/plugged/issues/11. By hand: everything else, including computer model and RAM.
- intel-desktop: real parts are the board, processor, graphics card, its address and its root port, from github.com/windows-GPU-UNLOCK/Windows-GPU-UNLOCK/issues/160. By hand: everything else.
- laptop-soldered-plus-sodimm, laptop-emmc: HAND-MADE for the upgrade facts, from the rows of laptop-two-gpus. Names of the soldered RAM and the way Windows reports eMMC (bus type MMC) follow the documentation, not a real recording.
- slow-desktop: intel-desktop changed by hand: one network chip never answers, git never answers, python.exe is only the Store stub, no graphics driver, RAM named A1 to D1, one slot with and two without a bus number.
- nothing-readable: every reading command returns nothing.

Not covered: dual Xeon workstation, Windows on ARM, virtual machine.
