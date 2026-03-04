class ScreenAnalyzer {

    HashMap <int[], String> map;
    int brightnessThreshold;
    PApplet app; 
    ScreenAnalyzer(PApplet app) {
        this.app = app;
        this.map = initMap();
        this.brightnessThreshold = 35;
    }

    HashMap <int[], String> initMap() {
        HashMap <int[], String> map = new HashMap <> ();
        map.put(new int[] { 178, 152, 49 }, "o");
        map.put(new int[] { 49, 178, 130 }, "i");
        map.put(new int[] { 179, 99, 50 }, "l");
        map.put(new int[] { 78, 61, 164 }, "j");
        map.put(new int[] { 164, 61, 154 }, "t");
        map.put(new int[] { 130, 178, 49 }, "s");
        map.put(new int[] { 180, 52, 59 }, "z");
        return map;
    }

    int[] closestColor(HashMap <int[], String> map, int[] in_col) {
        int[] closest = null;
        int best_diff = 100000000;
        for (int[] col: map.keySet()) {
            int diff = colorDist(in_col, col);
            if (diff < best_diff) {
                best_diff = diff;
                closest = col;
            }
        }
        return closest;
    }

    int colorDist(int[] col1, int[] col2) {
        int dist = 0;
        for (int i = 0; i < 3; i++)
            dist += abs(col1[i] - col2[i]);
        return dist;
    }

    String approxColToPiece(color c) {
        int[] colArr = new int[] {
            (int) red(c), (int) green(c), (int) blue(c)
        };
        int[] closest = closestColor(map, colArr);
        return map.get(closest);
    }

    String[] getNext(PImage screen) {
        String[] pieces = new String[5];
        int x = 1133;
        for (int yi = 0; yi < 5; yi++) {
            int y = 345 + 97 * yi;
            strokeWeight(10);
            stroke(255, 0, 0);
            point(x, y);
            strokeWeight(20);
            color c = screen.get(x, y);
            pieces[yi] = approxColToPiece(c);

            int pieceBoard = shapes.get(pieces[yi]).get(0)[0];
            stroke(color(255, 255, 255, 0));
            ShapeUtil.drawBoard(app, pieceBoard, c, clear, x + 100, y, 30);
        }
        return pieces;
    }

    String getHold(PImage screen) {
        int x = 811;
        int y = 333;
        strokeWeight(10);
        stroke(255, 0, 0);
        point(x, y);
        strokeWeight(20);
        color c = screen.get(x, y);
        String piece = approxColToPiece(c);

        int pieceBoard = shapes.get(piece).get(0)[0];
        stroke(color(255, 255, 255, 0));
        ShapeUtil.drawBoard(app, pieceBoard, c, clear, x - 200, y - 50, 30);
        
        return brightness(c) < brightnessThreshold ? "h" : piece;
    }

    String getCurrent(PImage screen) {
        for (int yi = 21; yi >= 8; yi--) {
            for (int xi = 0; xi < 4; xi++) {
                int x = 911 + xi * 32;
                int y = 885 - yi * 32;
                strokeWeight(10);
                stroke(255, 0, 0);
                point(x, y);
                color c = screen.get(x, y);
                if (brightness(c) > brightnessThreshold) {
                    String piece = approxColToPiece(c);

                    int pieceBoard = shapes.get(piece).get(0)[0];
                    stroke(color(255, 255, 255, 0));
                    ShapeUtil.drawBoard(app, pieceBoard, c, clear, 1233, 220, 40);

                    return piece; //found the piece :) 
                }
            }
        }
        //piece not found
        return "";
    }

    String[] getUpcoming(PImage screen) {
        String current = getCurrent(screen);    
        String[] next = getNext(screen);
        if(current.length() == 0)   
            return next;

        String[] upcoming = new String[next.length + 1];
        upcoming[0] = current; 
        for(int i = 0; i < next.length; i++)
            upcoming[i + 1] = next[i];
        return upcoming; 
    }

    int getBoard(PImage screen) {
        int board = 0;
        for (int yi = 0; yi < 8; yi++) {
            for (int xi = 0; xi < 4; xi++) {
                int x = 911 + xi * 32;
                int y = 885 - yi * 32;

                color c = screen.get(x, y);
                int bit = ((int) brightness(c) > brightnessThreshold ? 1 : 0);
                board |= bit << (3 - xi) + 4 * yi;
            }
        }
        return board;

    }

}