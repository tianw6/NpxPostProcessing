% specify all of the cluster id of modulated units in each day's recording
npxUnits = struct;

npxUnits(end).date = '20230728';
npxUnits(end).cluId = [3 7 8 30 35 38 41 51 60 67 69 85 97 109 131 195 212 233 236 237 254];


npxUnits(end+1).date = '20230811';
npxUnits(end).cluId = [0 1 3 12 13 21 35 54 73 89 90 99 129 145 147 171 179 183 184 191, ...
	210 222 224 229 234 235 236 240 241 252 255 262 266 269 270 273 277 286 288 292, ... 
	294 296 301 306 316 318 319 322 323 328 329];

npxUnits(end+1).date = '20230818';
npxUnits(end).cluId = [18 34 74 75 77 125 163 166 192 195 196 197 198 212 256 268 271 301 315 327, ... 
        328 341 348 359 379 380 392 402 403 405 406 407 412 418 437 438 441 447]

npxUnits(end+1).date = '20230818_b1';
npxUnits(end).cluId = [2 12 67 79 81 125 129 136 154 156 190 192 193];


