package util;

import com.amazonaws.auth.AWSStaticCredentialsProvider;
import com.amazonaws.auth.BasicAWSCredentials;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.AmazonS3ClientBuilder;

public class FilebaseConfig {

    private static final String ACCESS_KEY = "30A0BF7C6578ABF4DD8C";
    private static final String SECRET_KEY = "PHxwmeELHiwkA2RoKMXmHx0prYq4lRHyQXgN2qG8";

    public static AmazonS3 getClient() {

        BasicAWSCredentials credentials =
                new BasicAWSCredentials(ACCESS_KEY, SECRET_KEY);

        return AmazonS3ClientBuilder.standard()
                .withCredentials(new AWSStaticCredentialsProvider(credentials))
                .withEndpointConfiguration(
                        new AmazonS3ClientBuilder.EndpointConfiguration(
                                "https://s3.filebase.com", "us-east-1"))
                .withPathStyleAccessEnabled(true)
                .build();
    }
}
