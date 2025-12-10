package com.partysnap.service;

import com.partysnap.xml.parser.XPathQueryEngine;
import jakarta.enterprise.context.RequestScoped;
import org.w3c.dom.NodeList;
import java.io.File;
import java.util.ArrayList;
import java.util.List;

@RequestScoped
public class XPathQueryService {

    public List<String> executeQuery(String xmlFilePath, String xpathExpression) throws Exception {
        NodeList nodes = XPathQueryEngine.executeQuery(new File(xmlFilePath), xpathExpression);
        List<String> results = new ArrayList<>();
        for (int i = 0; i < nodes.getLength(); i++) {
            results.add(nodes.item(i).getTextContent());
        }
        return results;
    }
}
