import java.awt.*; 
import java.awt.image.*;

class ScreenReader {
    Robot robot;
    Rectangle screenRect;
    PApplet parent;

    // reuse
    PImage frame;

    ScreenReader(PApplet parent, int screenIndex) {
        this.parent = parent;
        try {
            robot = new Robot();

            GraphicsEnvironment ge = GraphicsEnvironment.getLocalGraphicsEnvironment();
            GraphicsDevice[] screens = ge.getScreenDevices();

            if (screenIndex >= screens.length) screenIndex = 0;

            screenRect = screens[screenIndex].getDefaultConfiguration().getBounds();

            frame = parent.createImage(screenRect.width, screenRect.height, RGB);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    PImage capture() {
        BufferedImage img = robot.createScreenCapture(screenRect);

        // Fast path for common capture format
        int[] src = ((DataBufferInt) img.getRaster().getDataBuffer()).getData();

        frame.loadPixels();
        System.arraycopy(src, 0, frame.pixels, 0, frame.pixels.length);
        frame.updatePixels();

        img.flush(); // important: release resources sooner
        return frame;
    }
}