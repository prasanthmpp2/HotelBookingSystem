package com.hotel;

import java.util.Properties;

import jakarta.activation.DataHandler;
import jakarta.activation.DataSource;
import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.MessagingException;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeBodyPart;
import jakarta.mail.internet.MimeMessage;
import jakarta.mail.internet.MimeMultipart;
import jakarta.mail.util.ByteArrayDataSource;

public class EmailUtil {

    /**
     * Send booking confirmation email. SMTP configuration is read from environment variables:
     * SMTP_HOST, SMTP_PORT, SMTP_USER, SMTP_PASS, SMTP_FROM (optional).
     *
     * Attach PDF when pdfBytes != null.
     */
    public static boolean sendBookingConfirmation(String to, String subject, String htmlBody, byte[] pdfBytes, String pdfFilename) {
        String host = System.getenv("SMTP_HOST");
        String port = System.getenv("SMTP_PORT");
        String user = System.getenv("SMTP_USER");
        String pass = System.getenv("SMTP_PASS");
        String from = System.getenv("SMTP_FROM");

        if (host == null || user == null || pass == null) {
            // SMTP not configured
            return false;
        }

        Properties props = new Properties();
        props.put("mail.smtp.host", host);
        props.put("mail.smtp.port", port == null ? "587" : port);
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(user, pass);
            }
        });

        try {
            MimeMessage msg = new MimeMessage(session);
            msg.setFrom(new InternetAddress(from == null ? user : from));
            msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to, false));
            msg.setSubject(subject);

            if (pdfBytes != null) {
                MimeBodyPart textPart = new MimeBodyPart();
                textPart.setContent(htmlBody, "text/html; charset=utf-8");

                MimeBodyPart attach = new MimeBodyPart();
                DataSource ds = new ByteArrayDataSource(pdfBytes, "application/pdf");
                attach.setDataHandler(new DataHandler(ds));
                attach.setFileName(pdfFilename == null ? "confirmation.pdf" : pdfFilename);

                MimeMultipart mp = new MimeMultipart();
                mp.addBodyPart(textPart);
                mp.addBodyPart(attach);

                msg.setContent(mp);
            } else {
                msg.setContent(htmlBody, "text/html; charset=utf-8");
            }

            Transport.send(msg);
            return true;
        } catch (MessagingException me) {
            me.printStackTrace();
            return false;
        }
    }
}
