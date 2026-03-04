static class BoardUtil {
    static boolean canDropFurther(int board, int piece) {
        //collision with ground (going down 1 more is too much)
        // bottom row bitmask 
        boolean groundCheck = ((piece & 0b1111) == 0); // false if touching 

        //collision with pieces (going down 1 more is too much)
        boolean boardCheck = (((piece >>> 4) & board) == 0); // false if touching 

        //if either are false it means that going down one more row will cause a collision
        return groundCheck && boardCheck;  
    }

    static int dropPiece(int board, int piece, int height) {
        int shift = 8 - height; 
        piece >>>= 4*shift; 
        if(!canDropFurther(board, piece)) 
            return -1;
        for (; canDropFurther(board, piece); piece >>>= 4) {
        }
        return board | piece; 
    }

    static int deleteRow(int board, int row) {
        int shift = row * 4;

        int lowMask = (1 << shift) - 1;   // bits below the row
        int low  = board & lowMask;

        int high = board >>> (shift + 4);  // everything above the row

        return (high << shift) | low;
    }

    static int clearLines(int board) {
        if(board == -1) 
            return board;
        int mask = 0b1111;
        for(int row = 0; row < 8; row++) {
            if((board & (mask << 4*row)) == (0b1111 << 4*row)) {
                board = deleteRow(board, row);
                row--; 
            }
        }
        return board;
    }

    static int placePiece(int board, int piece, int height) {
        board = dropPiece(board, piece, height); 
        board = (board == -1 ? -1 : clearLines(board));
        return board;
    }
}