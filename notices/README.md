# Source and notices

This Blood implementation and the local comparison and reporting code use the [Apache License 2.0](../LICENSE).

The source for the index functions in [table.blood](../table.blood) is [efficient/libcuckoo at ffd968880e11a48873ed30295d2d2e062137d378](https://github.com/efficient/libcuckoo/tree/ffd968880e11a48873ed30295d2d2e062137d378), specifically the hash folding and alternate bucket computation in libcuckoo/cuckoohash_map.hh. The Blood file identifies the changes. Copyright (C) 2013, Carnegie Mellon University and Intel Corporation. Keep the [original notice](libcuckoo.txt) with the full license. The pinned tree contains no separate NOTICE file.

The checkout under comparison/upstream retains the original files and notices. The stock benchmark uses [PCG](PCG.txt), copyright 2014 Melissa O'Neill, under Apache 2.0. The original unit tests include [Acutest](Acutest.txt), copyright 2013–2023 Martin Mitáš and 2019 Garrett D'Amore, under the MIT terms in that header. Acutest is outside the executed targets. Neither third-party component enters the product. No original fixtures are copied into the Blood tests.
