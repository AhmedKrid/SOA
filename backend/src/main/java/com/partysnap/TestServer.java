package com.partysnap;

import org.eclipse.jetty.server.Server;
import org.eclipse.jetty.webapp.WebAppContext;

public class TestServer {
    public static void main(String[] args) throws Exception {
        Server server = new Server(8080);
        
        WebAppContext webapp = new WebAppContext();
        webapp.setContextPath("/partysnap");
        webapp.setWar("target/partysnap.war");
        
        server.setHandler(webapp);
        server.start();
        
        System.out.println("Server started at http://localhost:8080/partysnap");
        System.out.println("Press Ctrl+C to stop");
        
        server.join();
    }
}