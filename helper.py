import itertools

piece_names = 'oiljtsz'


def valid(seq): 
    counts = dict()
    for piece in seq:
        counts[piece] = counts.get(piece, 0) + 1
    repeat = False
    for v in counts.values():
        if v > 2: 
            return False
        if v > 1:
            if repeat:
                return False
            else:
                repeat = True
    return True            

#perms = itertools.permutations(piece_names)
#all_7bags = [''.join(x) for x in list(perms)]

char = [x for x in piece_names]
all_6seq = [''.join(x) for x in list(itertools.product(char, repeat=4))]

realreal = [x for x in all_6seq if valid(x)]

print(f'Big one: {len(all_6seq)}\nSmall one: {len(realreal)}')