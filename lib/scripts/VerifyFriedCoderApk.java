import com.android.apksig.ApkVerifier;
import java.io.File;
import java.security.MessageDigest;
import java.security.cert.X509Certificate;
import java.util.HexFormat;
import java.util.List;

public class VerifyFriedCoderApk {
    public static void main(String[] args) throws Exception {
        if (args.length != 2 || !args[1].matches("[0-9a-f]{64}")) {
            throw new IllegalArgumentException("Usage: VerifyFriedCoderApk <apk> <expected-sha256>");
        }
        File apk = new File(args[0]);
        ApkVerifier.Result result = new ApkVerifier.Builder(apk).build().verify();
        if (!result.isVerified()) {
            throw new SecurityException(apk.getName() + ": cryptographic APK signature verification failed");
        }
        List<X509Certificate> certificates = result.getSignerCertificates();
        if (certificates.size() != 1) {
            throw new SecurityException(apk.getName() + ": expected exactly one verified signer");
        }
        byte[] der = certificates.get(0).getEncoded();
        String actual = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(der));
        System.out.println(apk.getName() + ": public signing certificate SHA256: " + actual);
        if (!actual.equals(args[1])) {
            throw new SecurityException("Signing certificate differs from existing FriedCoder APK");
        }
        System.out.println(apk.getName() + ": compatible signing certificate " + actual);
    }
}
