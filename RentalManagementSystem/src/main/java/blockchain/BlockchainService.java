package blockchain;

import java.math.BigInteger;
import java.util.Arrays;
import java.util.Optional;

import org.web3j.abi.FunctionEncoder;
import org.web3j.abi.datatypes.Function;
import org.web3j.abi.datatypes.Utf8String;
import org.web3j.crypto.Credentials;
import org.web3j.protocol.Web3j;
import org.web3j.protocol.core.methods.response.EthSendTransaction;
import org.web3j.protocol.core.methods.response.TransactionReceipt;
import org.web3j.protocol.http.HttpService;
import org.web3j.tx.RawTransactionManager;

public class BlockchainService {

    private static final String PRIVATE_KEY =
        "0xaa840897785ced644ec03b7c77e496ce04a4b4af579b5cf67a4c5a5fded8c213";

	
	  private static final String CONTRACT_ADDRESS =
	 "0x553773e2A008F088A49Fbf02e2B0cbf525f2Cfcb";
	
    private static final String GANACHE_URL =
        "http://127.0.0.1:7545";

    /* ================= STORE AGREEMENT ================= */

    public static String storeAgreement(
            String tenant,
            String owner,
            String agreementHash) throws Exception {

        Web3j web3j = Web3j.build(new HttpService(GANACHE_URL));
        Credentials credentials = Credentials.create(PRIVATE_KEY);

        Function function = new Function(
            "storeAgreement",
            Arrays.asList(
                new Utf8String(tenant),
                new Utf8String(owner),
                new Utf8String(agreementHash)
            ),
            Arrays.asList()
        );

        return sendTransaction(web3j, credentials, function);
    }

    /* ================= SIMPLE AGREEMENT ================= */

    public static String storeAgreement(String agreementHash) throws Exception {
        return storeAgreement("TENANT", "OWNER", agreementHash);
    }

    /* ================= STORE TERMINATION ================= */

    public static String storeTermination(
            String tenantName,
            String ownerName,
            String cid) throws Exception {

        Web3j web3j = Web3j.build(new HttpService(GANACHE_URL));
        Credentials credentials = Credentials.create(PRIVATE_KEY);

        Function function = new Function(
            "storeTermination",
            Arrays.asList(
                new Utf8String(tenantName),
                new Utf8String(ownerName),
                new Utf8String(cid)
            ),
            Arrays.asList()
        );

        return sendTransaction(web3j, credentials, function);
    }

    /* ================= COMMON TX METHOD ================= */

    private static String sendTransaction(
            Web3j web3j,
            Credentials credentials,
            Function function) throws Exception {

        String encodedFunction =
            FunctionEncoder.encode(function);

        RawTransactionManager txManager =
            new RawTransactionManager(web3j, credentials);

        BigInteger gasPrice = BigInteger.valueOf(20_000_000_000L); // 20 Gwei
        BigInteger gasLimit = BigInteger.valueOf(6_000_000);      // 6M

        EthSendTransaction tx = txManager.sendTransaction(
            gasPrice,
            gasLimit,
            CONTRACT_ADDRESS,
            encodedFunction,
            BigInteger.ZERO
        );

        if (tx.hasError()) {
            throw new RuntimeException(
                "Blockchain Error: " + tx.getError().getMessage());
        }

        String txHash = tx.getTransactionHash();
        System.out.println("TX HASH: " + txHash);

        // wait for mining
        Optional<TransactionReceipt> receipt;
        do {
            receipt = web3j
                .ethGetTransactionReceipt(txHash)
                .send()
                .getTransactionReceipt();
            Thread.sleep(1000);
        } while (!receipt.isPresent());

        System.out.println(
            "BLOCK: " + receipt.get().getBlockNumber());

        return txHash;
    }
}
