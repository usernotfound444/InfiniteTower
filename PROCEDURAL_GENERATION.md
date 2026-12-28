# Procedural generation

Each 240-pixel chunk is keyed by the run seed and integer chunk index. Its entrance and exit are centered at x=320, so adjacent chunks connect. Five primary ledges rise approximately 48 pixels each. The generator samples bounded horizontal offsets and small height variation at higher tiers.

The reachability graph uses the selected character's jump, gravity, speed and air acceleration at 60 Hz. It simulates a standing takeoff, reserves 120 ms for reaction, and uses 82% of the resulting horizontal distance. A graph search must connect entrance to exit. After 12 rejected candidates a deterministic center route is used.

Primary ledges are stationary and one-way. They do not require a dash, pickup or wall jump. Optional moving ledges are checked at 16 phase samples against their anchor in both directions. Timed ledges can be absent, so they never form part of the mandatory route. The validator is conservative about center-to-center travel and does not prove every possible player state or hazard timing.

Mist speed grows from 26 to a cap of 48 pixels per second before mode scaling. Rest sections reduce it to 70%. Difficulty changes ledge width and spacing variation, then rotates biomes. The game rebases every 2400 pixels and unloads chunks more than three behind the current chunk.
