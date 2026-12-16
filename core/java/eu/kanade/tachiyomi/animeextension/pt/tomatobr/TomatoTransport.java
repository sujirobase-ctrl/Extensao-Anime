package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import javax.net.ssl.HttpsURLConnection;
import okhttp3.Headers;
import okhttp3.Interceptor;
import okhttp3.MediaType;
import okhttp3.Protocol;
import okhttp3.Request;
import okhttp3.Response;
import okhttp3.ResponseBody;

public final class TomatoTransport implements Interceptor {
    private final Runnable rejected;

    public static final class JsonBody {
        final String json;

        public JsonBody(String str) {
            this.json = str;
        }
    }

    public TomatoTransport(Runnable runnable) {
        this.rejected = runnable;
    }

    public Response intercept(Interceptor.Chain chain) throws IOException {
        Request request = chain.request();
        if (!"https".equals(request.url().scheme()) || !"prod-api.tomatoanimes.com".equals(request.url().host())) {
            return chain.proceed(request);
        }
        if (chain.call().isCanceled()) {
            throw new IOException("Consulta cancelada.");
        }
        JsonBody jsonBody = (JsonBody) request.tag(JsonBody.class);
        if (!"GET".equals(request.method()) && (!"POST".equals(request.method()) || jsonBody == null)) {
            return chain.proceed(request);
        }
        long jCurrentTimeMillis = System.currentTimeMillis();
        HttpsURLConnection httpsURLConnection = (HttpsURLConnection) new URL(request.url().toString()).openConnection();
        try {
            httpsURLConnection.setInstanceFollowRedirects(false);
            httpsURLConnection.setConnectTimeout(15000);
            httpsURLConnection.setReadTimeout(15000);
            httpsURLConnection.setRequestMethod(request.method());
            for (String str : request.headers().names()) {
                if (!str.equalsIgnoreCase("Accept-Encoding") && !str.equalsIgnoreCase("Content-Length") && !str.equalsIgnoreCase("Host") && !str.equalsIgnoreCase("Connection")) {
                    httpsURLConnection.setRequestProperty(str, request.header(str));
                }
            }
            if (jsonBody != null) {
                byte[] bytes = jsonBody.json.getBytes(StandardCharsets.UTF_8);
                try {
                    httpsURLConnection.setDoOutput(true);
                    httpsURLConnection.setRequestProperty("Content-Type", "application/json; charset=utf-8");
                    httpsURLConnection.setFixedLengthStreamingMode(bytes.length);
                    OutputStream outputStream = httpsURLConnection.getOutputStream();
                    try {
                        outputStream.write(bytes);
                        if (outputStream != null) {
                            outputStream.close();
                        }
                        Arrays.fill(bytes, (byte) 0);
                    } catch (Throwable th) {
                        if (outputStream != null) {
                            try {
                                outputStream.close();
                            } catch (Throwable th2) {
                                th.addSuppressed(th2);
                            }
                        }
                        throw th;
                    }
                } catch (Throwable th3) {
                    Arrays.fill(bytes, (byte) 0);
                    throw th3;
                }
            }
            int responseCode = httpsURLConnection.getResponseCode();
            Headers.Builder builder = new Headers.Builder();
            for (Map.Entry entry : httpsURLConnection.getHeaderFields().entrySet()) {
                if (entry.getKey() != null) {
                    Iterator it = ((List) entry.getValue()).iterator();
                    while (it.hasNext()) {
                        builder.add((String) entry.getKey(), (String) it.next());
                    }
                }
            }
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            InputStream errorStream = responseCode >= 400 ? httpsURLConnection.getErrorStream() : httpsURLConnection.getInputStream();
            if (errorStream != null) {
                try {
                    byte[] bArr = new byte[8192];
                    while (true) {
                        int i = errorStream.read(bArr);
                        if (i != -1) {
                            if (chain.call().isCanceled()) {
                                throw new IOException("Consulta cancelada.");
                            }
                            if (byteArrayOutputStream.size() + i > 4194304) {
                                throw new IOException("Resposta Tomato excedeu o limite.");
                            }
                            byteArrayOutputStream.write(bArr, 0, i);
                        } else {
                            if (errorStream == null) {
                                break;
                            }
                            errorStream.close();
                            break;
                        }
                    }
                } catch (Throwable th4) {
                    if (errorStream != null) {
                        try {
                            errorStream.close();
                        } catch (Throwable th5) {
                            th4.addSuppressed(th5);
                        }
                    }
                    throw th4;
                }
            }
            if (responseCode == 401) {
                this.rejected.run();
            }
            String responseMessage = httpsURLConnection.getResponseMessage();
            Response.Builder builderCode = new Response.Builder().request(request).protocol(Protocol.HTTP_1_1).code(responseCode);
            if (responseMessage == null) {
                responseMessage = "";
            }
            Response responseBuild = builderCode.message(responseMessage).headers(builder.build()).body(ResponseBody.create(byteArrayOutputStream.toByteArray(), MediaType.parse(httpsURLConnection.getContentType()))).sentRequestAtMillis(jCurrentTimeMillis).receivedResponseAtMillis(System.currentTimeMillis()).build();
            httpsURLConnection.disconnect();
            return responseBuild;
        } catch (Throwable th6) {
            httpsURLConnection.disconnect();
            throw th6;
        }
    }
}
