static class ShapeUtil { 
    static ArrayList<Integer> flattenShapes(HashMap<String, ArrayList<int[]>> shapes) {
        ArrayList<Integer> rawShapes = new ArrayList<>(); 
        String pieceNames = "oiljtsz";
        for(char c : pieceNames.toCharArray()) {
            ArrayList<int[]> rotation = shapes.get(c + "");
            for(int[] shapePair : rotation) {
                int shape = shapePair[0], places = shapePair[1];
                for(int shift = 0; shift < places; shift++) {
                    rawShapes.add(shape >>> shift);
                }    
            }
        }
        return rawShapes;
    }

    static int parseBinaryInt(String binaryInt) {
        assert binaryInt.length() == 32 : "Provided String not length 32";
        char[] bits = binaryInt.toCharArray();
        int output = 0;
        for(int i = 0; i < 32; i++) 
            output |= ((bits[31 - i] - 0x30) << i);           
        return output;
    } 

    static String toBinStr(int x) {
        char[] binStr = new char[32];
        for(int i = 0; i < 32; i++)
            binStr[31 - i] = (char)(((x >> i) & 1) + 0x30);
        return new String(binStr);
    }

    static HashMap<String, ArrayList<int[]>> parseShapes(PApplet app, String path) {
        HashMap<String, ArrayList<int[]>> map = new HashMap<String, ArrayList<int[]>>();
        //read strings 
        String[] records = app.loadStrings(path); 
        for(String record : records) {
            String[] pair = record.split(":");
            map.put(pair[0], parseRecord(pair[1]));    
        }
        return map;
    }

    static int pieceStringToInt(String rawPiece) {
        String padded = rightPad(rawPiece, '0');
        return parseBinaryInt(padded);
    }

    static ArrayList<int[]> parseRecord(String record) {
        String[] rotations = record.split(",");
        ArrayList<int[]> shape = new ArrayList<int[]>();
        for(int i = 0; i < rotations.length; i++) {
            String[] shapeParts = rotations[i].split("\\|");
            int form = pieceStringToInt(shapeParts[0]);
            int move = Integer.parseInt(shapeParts[1]);   
            shape.add(new int[]{form, move});
        }
        return shape;
    }

    static String rightPad(String str, char c) {
        char[] input = str.toCharArray();
        char[] paddedBits = new char[32];
        for(int i = 0; i < 32; i++)
            paddedBits[i] = (i < input.length ? input[i] : c);
        return new String(paddedBits);
    }

    static String leftPad(String str, char c) {
        char[] bits = str.toCharArray();
        char[] paddedBits = new char[32];
        int diff = 32 - bits.length;
        for(int i = 0; i < 32; i++) 
            paddedBits[i] = (i >= diff ? bits[i - diff] : '0');    
        return new String(paddedBits);
    }

    static String formatBoard(int board, boolean flat, int width) {
        String bitStr = toBinStr(board);
        return bitStr.replaceAll("(.{" + width + "})", "$1" + (flat ? " " : "\n")).trim();
    }

    static void drawBoard(PApplet app, int board, color fg, color bg, int x, int y, int cellSize) {
        String[] rows = formatBoard(board, false, 4).split("\n");
        for(int i = 0; i < 8; i++) {
            char[] chrs = rows[i].toCharArray();
            for(int j = 0; j < 4; j++) {
                app.fill((chrs[j] == '1' ? fg : bg));
                app.strokeWeight(2);
                app.rect(x + cellSize*j, y + cellSize*i, cellSize, cellSize);    
            }    
        }
    }

    static void drawBoardHistory(PApplet app, int init_board, BoardHistory bh, ArrayList<Integer> flatShapes, int x, int y, int cellSize) {
        int fg = app.color(25, 25, 200);
        int bg = app.color(20, 20, 100);
        int red = app.color(190, 25, 60);
        int clear = app.color(255, 255, 255, 0);
        
        int[] boards = bh.makeBoards(init_board);
        for(int i = 0; i < boards.length; i++) {
            int xb = x + (i % 6)*cellSize*5;
            int yb = y + (i > 5 ? cellSize*9 : 0);
            ShapeUtil.drawBoard(app, boards[i], fg, bg, xb, yb, cellSize);
            if(i != boards.length - 1) 
                ShapeUtil.drawBoard(app, flatShapes.get(bh.history[i]), red, clear, xb, yb, cellSize);
        }
    }
}