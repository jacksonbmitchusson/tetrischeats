class Logger {
    ArrayDeque<String> log;
    int x, y, tSize;  
    Logger(int x, int y, int tSize) {
        this.log = new ArrayDeque<String>();
        this.x = x;
        this.y = y; 
        this.tSize = tSize; 
    }    

    void add(String msg) {
        log.offer(msg);
        if(log.size() > 20) 
            log.poll();
    }

    void display() {
        if(log.peek() != null) {
            int yi = y; 
            for(String s : log) {
                fill(0);
                textSize(tSize);
                text(s, x, yi);
                yi += tSize*1;
            }   
        }
    }
}