package com.example.myapplication;

import android.graphics.Bitmap;

public class MainActivity {
    static {
        System.loadLibrary("PhonePokerOCR");
    }
   
    /**
     * A native method that is implemented by the 'myapplication' native library,
     * which is packaged with this application.
     */

    public native long InitRecognizer(String modelFile);

    public native void ReleaseRecognizer(long recognizerLock);

    public native String RecognizerNativeLibCallByBitmap(Bitmap bitmapSrc, long recognizerLock);
}