package vn.kyoz.godot.share;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.util.Log;

import androidx.annotation.NonNull;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.io.File;
import java.util.HashSet;
import java.util.Set;

public class Share extends GodotPlugin {
    private static final String TAG = "GodotShare";

    public Share(Godot godot) {
        super(godot);
    }

    @NonNull
    @Override
    public String getPluginName() {
        return "Share";
    }


    @NonNull
    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new HashSet<>();

        signals.add(new SignalInfo("share_error", String.class));

        return signals;
    }

    @UsedByGodot
    public void shareText(String title, String subject, String content) {
        Log.d(TAG, "called shareText()");
        Intent shareIntent = new Intent(Intent.ACTION_SEND);
        shareIntent.setType("text/plain");
        shareIntent.putExtra(Intent.EXTRA_SUBJECT, subject);
        shareIntent.putExtra(Intent.EXTRA_TEXT, content);
        openChooser(shareIntent, title);
    }

    @UsedByGodot
    public void shareImage(String image_path, String title, String subject, String content) {
        Log.d(TAG, "called shareImage()");
        Activity activity = getActivity();
        if (activity == null) {
            emitError("ERROR_UNKNOWN", null);
            return;
        }

        File file = new File(image_path);
        if (!file.isFile()) {
            emitError("ERROR_IMAGE_FILE", null);
            return;
        }

        Uri uri;
        try {
            uri = ShareFileProvider.getUriForFile(activity, activity.getPackageName(), file);
        } catch (Exception e) {
            // The image must be inside the user data folder
            emitError("ERROR_IMAGE_FILE", e);
            return;
        }

        Intent shareIntent = new Intent(Intent.ACTION_SEND);
        shareIntent.setType("image/*");
        shareIntent.putExtra(Intent.EXTRA_STREAM, uri);
        shareIntent.putExtra(Intent.EXTRA_SUBJECT, subject);
        shareIntent.putExtra(Intent.EXTRA_TEXT, content);
        shareIntent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        openChooser(shareIntent, title);
    }

    private void openChooser(Intent shareIntent, String title) {
        Activity activity = getActivity();
        if (activity == null) {
            emitError("ERROR_UNKNOWN", null);
            return;
        }

        try {
            activity.startActivity(Intent.createChooser(shareIntent, title));
        } catch (Exception e) {
            emitError("ERROR_UNKNOWN", e);
        }
    }

    private void emitError(String errorCode, Exception e) {
        Log.e(TAG, errorCode, e);
        emitSignal("share_error", errorCode);
    }
}
