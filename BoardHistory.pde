class BoardHistory {
    int board;
    byte[] history;

    BoardHistory(int board, byte[] history) {
        this.board = board;
        this.history = (history == null ? new byte[0] : history);
    }    
    
    BoardHistory next(int new_board, byte piece_index) {
        byte[] new_history = new byte[this.history.length + 1];
        for(int i = 0; i < this.history.length; i++)
            new_history[i] = this.history[i];
        new_history[new_history.length - 1] = piece_index;  
        return new BoardHistory(new_board, new_history);          
    }

    //Removes first piece
    void condense() {
        byte[] new_history = new byte[this.history.length - 1];
        for(int i = 1; i < this.history.length; i++)
            new_history[i - 1] = this.history[i];  
        this.history = new_history;        
    }

    int[] makeBoards(int init_board) {
        int[] boards = new int[history.length + 1]; 
        boards[0] = init_board;
        for(int i = 0; i < history.length; i++) 
            boards[i + 1] = BoardUtil.placePiece(boards[i], flatShapes.get(history[i]), 8);
        return boards;
    }
}
