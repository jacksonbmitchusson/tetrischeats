import java.util.*;

// arbitrarily chosen order
String piece_names = "oiljtsz";

// define function (board, piece, position) -> newBoard
// implement line clearing 
int rows = 8;

// 32 bit integer with each group of 4 bits representing a row of material in a 4x8 tetris grid 
int board = 0b0;

// Mapping of char to int range of pieces in flatShapes
HashMap<String, int[]> rangeMap;

// piece name maps to list of pairs -> List[Rotation: (shape, places)] 
HashMap<String, ArrayList<int[]>> shapes; 
ArrayList<Integer> flatShapes;

BoardHistory plan; 
int plan_board; 
int escape_plan = 0; 

ScreenReader reader;
ScreenAnalyzer analyzer; 
Logger logger; 

int fg = color(25, 25, 200);
int bg = color(20, 20, 100);
int red = color(190, 25, 60);
int clear = color(255, 255, 255, 0);

// Maps char -> int range [a, b)
HashMap<String, int[]> initRangeMap() { 
    HashMap<String, int[]> rangeMap = new HashMap<String, int[]>();    
    rangeMap.put("o", new int[]{0, 3});
    rangeMap.put("i", new int[]{3, 8});
    rangeMap.put("l", new int[]{8, 18});
    rangeMap.put("j", new int[]{18, 28});
    rangeMap.put("t", new int[]{28, 38});
    rangeMap.put("s", new int[]{38, 43});
    rangeMap.put("z", new int[]{43, 48});
    rangeMap.put("a", new int[]{0, 48});    
    return rangeMap;
}

String reverseRangeMap(byte x) {
    for(int i = 0; i < piece_names.length(); i++) {
        String piece = ""+piece_names.charAt(i);
        int[] range = rangeMap.get(piece);
        if(x >= range[0] && x < range[1])
            return piece; 
    }
    return "something done got fucked up";
}

int fuckedBoard(int pieces) {
    int board = 0; 
    for(int i = 0; i < pieces; i++) 
        board = BoardUtil.placePiece(board, flatShapes.get((int)random(flatShapes.size())), 8);
    return board;
}

int[] upcomingRange(BoardHistory bh, String[] upcoming) {
    int next_index = bh.history.length;
    String next = (upcoming != null && next_index < upcoming.length ? upcoming[next_index] : "a");
    return rangeMap.get(next);
}

BoardHistory search(int board_init, int target_board, String[] upcoming, int depth) {
    HashSet<Integer> seen = new HashSet<>();
    Queue<BoardHistory> bfs = new ArrayDeque<BoardHistory>();
    bfs.offer(new BoardHistory(board_init, null));

    while(bfs.size() != 0) {
        //print(bfs.size());
        BoardHistory current = bfs.poll();
        if(current.history.length > depth) 
            continue;        

        int[] range = upcomingRange(current, upcoming);
        for(byte pi = (byte)range[0]; pi < range[1]; pi++) {
            int new_board = BoardUtil.placePiece(current.board, flatShapes.get(pi), 8);
            if(new_board == target_board) {
                return current.next(new_board, pi);
            } else if(new_board != -1 && !seen.contains(new_board)) {
                seen.add(new_board);
                bfs.offer(current.next(new_board, pi));
            } 
        }
        
    }
    return null; 
}

boolean inPlan() {
    return plan != null && plan.history.length != 0;
}

boolean validatePlan(BoardHistory plan, String[] upcoming) {
    for(int i = 0; i < 3; i++) {
        int[] range = rangeMap.get(upcoming[i]); 
        if(i < plan.history.length) {
            if(!(plan.history[i] >= range[0] && plan.history[i] < range[1])) {
                logger.add("plan/reality mismatch!");
                return false;
            }
        }
    }
    return true;
}

boolean escapeConditions(int game_board, String[] upcoming, int next_board) {
    boolean not_next_step = game_board != next_board;
    boolean not_current_step = game_board != plan_board;
    return not_next_step && (not_current_step || !validatePlan(plan, upcoming));
}

void executing(int game_board, String[] upcoming) {
    int piece = flatShapes.get(plan.history[0]);
    int next_board = BoardUtil.placePiece(plan_board, piece, 8);
    if(escapeConditions(game_board, upcoming, next_board)) {
        escape_plan++;
    } else {
        escape_plan = 0; 
        if(game_board == next_board) {
            logger.add("Advancing plan!");
            plan.condense();
            plan_board = game_board; 
        }
    }
}

void planning(int game_board, String[] upcoming) {
    logger.add("Searching...");
    plan = search(game_board, 0, upcoming, 6);
    plan_board = game_board;    
    escape_plan = 0; 
}

void recommend(int game_board, String[] upcoming) {
    if(inPlan()) { 
        executing(game_board, upcoming);
        if(escape_plan > 15) {
            plan.history = new byte[0];
            escape_plan = 0; 
        }
    } else {
        planning(game_board, upcoming);
    }
}

void presentRecommend(PImage img) {
    image(img, 0, 0);
    
    int game_board = analyzer.getBoard(img); //Draws things 
    String[] upcoming = analyzer.getUpcoming(img); //Draws things 
    recommend(game_board, upcoming); 

    stroke(0);
    ShapeUtil.drawBoard(this, game_board, fg, bg, 200, 350, 80);
    if(plan != null)
        ShapeUtil.drawBoardHistory(this, plan_board, plan, flatShapes, 600, 1100, 45);
}

void init() {
    shapes = ShapeUtil.parseShapes(this, "shapes.txt");  
    flatShapes = ShapeUtil.flattenShapes(shapes);
    rangeMap = initRangeMap();
    reader = new ScreenReader(this, 0);
    analyzer = new ScreenAnalyzer(this);
    logger = new Logger(200, 1100, 40); 
}

void settings() {
    size(1920, 1920);
}

void setup() {
    moveToScreen(1);
    init();
    frameRate(30);
    //reset();
}

int index = 0;  
void draw() {
    background(255);
    PImage img = reader.capture();
    presentRecommend(img);
    logger.display();
}

void keyPressed() {
    if(keyCode == LEFT) {
        index = constrain(0, 0, 0);
    }
    if(keyCode == RIGHT) {
        index = constrain(0, 0, 0);
    }
}

void moveToScreen(int i) {
  java.awt.GraphicsDevice[] s =
    java.awt.GraphicsEnvironment
      .getLocalGraphicsEnvironment()
      .getScreenDevices();

  if (i < s.length) {
    java.awt.Rectangle r =
      s[i].getDefaultConfiguration().getBounds();
    surface.setLocation(r.x, r.y);
  }
}