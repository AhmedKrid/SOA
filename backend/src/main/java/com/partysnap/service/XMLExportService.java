package com.partysnap.service;

import com.partysnap.entity.Party;
import com.partysnap.repository.PartyRepository;
import com.partysnap.xml.jaxb.PartyListXML;
import com.partysnap.xml.jaxb.PartyXML;
import com.partysnap.xml.parser.JAXBParser;
import jakarta.enterprise.context.RequestScoped;
import jakarta.inject.Inject;
import java.io.File;
import java.util.ArrayList;
import java.util.List;

@RequestScoped
public class XMLExportService {

    @Inject
    private PartyRepository partyRepository;

    public void exportDataToXML(String filePath) throws Exception {
        List<Party> parties = partyRepository.findAll();
        PartyListXML partyListXML = new PartyListXML();
        List<PartyXML> partyXMLs = new ArrayList<>();

        for (Party party : parties) {
            PartyXML pXml = new PartyXML();
            pXml.setId(party.getId());
            pXml.setName(party.getName());
            pXml.setHostName(party.getHostName());
            // Populate photos/guests if needed
            partyXMLs.add(pXml);
        }
        partyListXML.setParties(partyXMLs);

        JAXBParser.marshal(partyListXML, new File(filePath));
    }
}
