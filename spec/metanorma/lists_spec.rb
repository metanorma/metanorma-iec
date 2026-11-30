require "spec_helper"

RSpec.describe Metanorma::Iec do
  before(:all) do
    @blank_hdr = blank_hdr_gen
  end

  it "processes simple lists" do
    output = Asciidoctor.convert(<<~"INPUT", backend: :iec, header_footer: true)
      #{ASCIIDOC_BLANK_HDR}
      * List 1
      * List 2
      * List 3

      . List A
      . List B
      . List C

      List D:: List E
      List F:: List G

    INPUT
        expect(strip_guid(output)).to be_xml_equivalent_to <<~"OUTPUT"
          <?xml version="1.0" encoding="UTF-8"?>
          <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="2.9.6" flavor="iec">
          <bibdata type="standard"><contributor><role type="author"/><organization>
          <name>International Electrotechnical Commission</name>
          <abbreviation>IEC</abbreviation></organization></contributor><contributor><role type="authorizer"><description>Agency</description></role><organization>
          <name>International Electrotechnical Commission</name>
          <abbreviation>IEC</abbreviation></organization></contributor><contributor><role type="publisher"/><organization>
          <name>International Electrotechnical Commission</name>
          <abbreviation>IEC</abbreviation></organization></contributor><language>en</language><script>Latn</script><status><stage>60</stage><substage>60</substage></status><copyright><from>2026</from><owner><organization>
          <name>International Electrotechnical Commission</name>
          <abbreviation>IEC</abbreviation></organization></owner></copyright><ext><doctype>standard</doctype><flavor>iec</flavor><stagename abbreviation="IS">International Standard</stagename></ext></bibdata><metanorma-extension><semantic-metadata><stage-published>true</stage-published></semantic-metadata>
          <presentation-metadata><toc-heading-levels>2</toc-heading-levels><html-toc-heading-levels>2</html-toc-heading-levels><doc-toc-heading-levels>3</doc-toc-heading-levels><pdf-toc-heading-levels>3</pdf-toc-heading-levels></presentation-metadata></metanorma-extension>
          <boilerplate><copyright-statement>
          
          <clause id="_" inline-header="false" obligation="normative"><p id="_" anchor="boilerplate-year">Copyright © 2026 IEC, Geneva, Switzerland</p>
          
          <p id="_" anchor="boilerplate-message">All rights reserved. Unless otherwise specified, no part of this publication may be reproduced or utilized in any form or by any means, electronic or mechanical, including photocopying and microfilm, without permission in writing from either IEC or IEC’s member National Committee in the country of the requester. If you have any questions about IEC copyright or have an enquiry about obtaining additional rights to this publication, please contact the address below or your local IEC member National Committee for further information.</p>
          
          <p id="_" anchor="boilerplate-name">IEC Central Office</p>
          
          <p id="_" anchor="boilerplate-address" align="left">3, rue de Varembé<br/> CH-1211 Geneva 20<br/> Switzerland<br/> Tel.: +41 22 919 02 11<br/> <link target="mailto:info@iec.ch">info@iec.ch</link><br/> <link target="https://www.iec.ch">www.iec.ch</link></p>
          </clause>
          </copyright-statement>
          
          <legal-statement>
          
          <clause id="_" inline-header="false" obligation="normative"><ol id="_" type="arabic"><li><p id="_">The International Electrotechnical Commission (IEC) is a worldwide organization for standardization comprising all national electrotechnical committees (IEC National Committees). The object of IEC is to promote international co-operation on all questions concerning standardization in the electrical and electronic fields. To this end and in addition to other activities, IEC publishes International Standards, Technical Specifications, Technical Reports, Publicly Available Specifications (PAS) and Guides (hereafter referred to as “IEC Publication(s)”). Their preparation is entrusted to technical committees; any IEC National Committee interested in the subject dealt with may participate in this preparatory work. International, governmental and non-governmental organizations liaising with the IEC also participate in this preparation. IEC collaborates closely with the International Organization for Standardization (ISO) in accordance with conditions determined by agreement between the two organizations.</p>
          </li>
          <li><p id="_">The formal decisions or agreements of IEC on technical matters express, as nearly as possible, an international consensus of opinion on the relevant subjects since each technical committee has representation from all interested IEC National Committees.</p>
          </li>
          <li><p id="_">IEC Publications have the form of recommendations for international use and are accepted by IEC National Committees in that sense. While all reasonable efforts are made to ensure that the technical content of IEC Publications is accurate, IEC cannot be held responsible for the way in which they are used or for any misinterpretation by any end user.</p>
          </li>
          <li><p id="_">In order to promote international uniformity, IEC National Committees undertake to apply IEC Publications transparently to the maximum extent possible in their national and regional publications. Any divergence between any IEC Publication and the corresponding national or regional publication shall be clearly indicated in the latter.</p>
          </li>
          <li><p id="_">IEC itself does not provide any attestation of conformity. Independent certification bodies provide conformity assessment services and, in some areas, access to IEC marks of conformity. IEC is not responsible for any services carried out by independent certification bodies.</p>
          </li>
          <li><p id="_">All users should ensure that they have the latest edition of this publication.</p>
          </li>
          <li><p id="_">No liability shall attach to IEC or its directors, employees, servants or agents including individual experts and members of its technical committees and IEC National Committees for any personal injury, property damage or other damage of any nature whatsoever, whether direct or indirect, or for costs (including legal fees) and expenses arising out of the publication, use of, or reliance upon, this IEC Publication or any other IEC Publications.</p>
          </li>
          <li><p id="_">Attention is drawn to the Normative references cited in this publication. Use of the referenced publications is indispensable for the correct application of this publication.</p>
          </li>
          <li><p id="_">Attention is drawn to the possibility that some of the elements of this IEC Publication may be the subject of patent rights. IEC shall not be held responsible for identifying any or all such patent rights.</p>
          </li>
          </ol>
          </clause>
          </legal-statement>
          
          <feedback-statement>
          
          <clause id="_" inline-header="false" obligation="normative">
          <title id="_">About the IEC</title>
          <p id="_">The International Electrotechnical Commission (IEC) is the leading global organization that prepares and publishes International Standards for all electrical, electronic and related technologies.</p>
          </clause>
          
          <clause id="_" inline-header="false" obligation="normative">
          <title id="_">About IEC publications</title>
          <p id="_">The technical content of IEC publications is kept under constant review by the IEC. Please make sure that you have the latest edition, a corrigenda or an amendment might have been published.</p>
          </clause>
          
          <clause id="_" inline-header="false" obligation="normative"><clause id="_" inline-header="false" obligation="normative">
          <title id="_">IEC Catalogue — <link target="https://webstore.iec.ch/catalogue:">webstore.iec.ch/catalogue</link></title>
          <p id="_">The stand-alone application for consulting the entire bibliographical information on IEC International Standards, Technical Specifications, Technical Reports and other documents. Available for PC, Mac OS, Android Tablets and iPad.</p>
          </clause>
          
          <clause id="_" inline-header="false" obligation="normative">
          <title id="_">IEC publications search — <link target="https://www.iec.ch/searchpub:">www.iec.ch/searchpub</link></title>
          <p id="_">The advanced search enables to find IEC publications by a variety of criteria (reference number, text, technical committee,…​). It also gives information on projects, replaced and withdrawn publications.</p>
          </clause>
          
          <clause id="_" inline-header="false" obligation="normative">
          <title id="_">IEC Just Published — <link target="https://webstore.iec.ch/justpublished:">webstore.iec.ch/justpublished</link></title>
          <p id="_">Stay up to date on all new IEC publications. Just Published details all new publications released. Available online and also once a month by email.</p>
          </clause>
          
          <clause id="_" inline-header="false" obligation="normative">
          <title id="_">Electropedia — <link target="http://www.electropedia.org">www.electropedia.org</link></title>
          <p id="_">The world’s leading online dictionary of electronic and electrical terms containing more than 30 000 terms and definitions in English and French, with equivalent terms in 14 additional languages. Also known as the International Electrotechnical Vocabulary (IEV) online.</p>
          </clause>
          
          <clause id="_" inline-header="false" obligation="normative">
          <title id="_">IEC Glossary — <link target="http://std.iec.ch/glossary:">std.iec.ch/glossary</link></title>
          <p id="_">More than 55 000 electrotechnical terminology entries in English and French extracted from the Terms and Definitions clause of IEC publications issued since 2002. Some entries have been collected from earlier publications of IEC TC 37, 77, 86 and CISPR.</p>
          </clause>
          
          <clause id="_" inline-header="false" obligation="normative">
          <title id="_">IEC Customer Service Centre — <link target="https://webstore.iec.ch/csc:">webstore.iec.ch/csc</link></title>
          <p id="_">If you wish to give us your feedback on this publication or need further assistance, please contact the Customer Service Centre: <link target="mailto:csc@iec.ch">csc@iec.ch</link>.</p>
          </clause>
          </clause>
          </feedback-statement>
          </boilerplate><sections><ul id="_"><li><p id="_">List 1</p>
          </li>
          <li><p id="_">List 2</p>
          </li>
          <li><p id="_">List 3</p>
          <ol id="_"><li><p id="_">List A</p>
          </li>
          <li><p id="_">List B</p>
          </li>
          <li><p id="_">List C</p>
          <dl id="_"><dt>List D</dt>
          <dd id="_"><p id="_">List E</p>
          </dd>
          <dt>List F</dt>
          <dd id="_"><p id="_">List G</p>
          </dd>
          </dl>
          </li>
          </ol>
          </li>
          </ul>
          </sections>
          </metanorma>
    OUTPUT
  end

  it "processes complex lists" do
    output = Asciidoctor.convert(<<~"INPUT", backend: :iec, header_footer: true)
      #{ASCIIDOC_BLANK_HDR}
      [[id]]
      * First
      * Second
      +
      --
      entry1

      entry2
      --

      [[id1]]
      [loweralpha]
      . First
      . Second
      [upperalpha]
      .. Third
      .. Fourth
      . Fifth
      . Sixth

      [lowerroman]
      . A
      . B
      [upperroman]
      .. C
      .. D
      [arabic]
      ... E
      ... F


      Notes1::
      Notes::  Note 1.
      +
      Note 2.
      +
      Note 3.

    INPUT
    expect(strip_guid(output)).to be_xml_equivalent_to <<~"OUTPUT"
      <?xml version="1.0" encoding="UTF-8"?>
<<<<<<< HEAD
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="2.9.5" flavor="iec">
=======
      <metanorma xmlns="https://www.metanorma.org/ns/standoc" type="semantic" version="2.9.6" flavor="iec">
>>>>>>> origin/main
      <bibdata type="standard"><contributor><role type="author"/><organization>
      <name>International Electrotechnical Commission</name>
      <abbreviation>IEC</abbreviation></organization></contributor><contributor><role type="authorizer"><description>Agency</description></role><organization>
      <name>International Electrotechnical Commission</name>
      <abbreviation>IEC</abbreviation></organization></contributor><contributor><role type="publisher"/><organization>
      <name>International Electrotechnical Commission</name>
      <abbreviation>IEC</abbreviation></organization></contributor><language>en</language><script>Latn</script><status><stage>60</stage><substage>60</substage></status><copyright><from>2026</from><owner><organization>
      <name>International Electrotechnical Commission</name>
      <abbreviation>IEC</abbreviation></organization></owner></copyright><ext><doctype>standard</doctype><flavor>iec</flavor><stagename abbreviation="IS">International Standard</stagename></ext></bibdata><metanorma-extension><semantic-metadata><stage-published>true</stage-published></semantic-metadata>
      <presentation-metadata><toc-heading-levels>2</toc-heading-levels><html-toc-heading-levels>2</html-toc-heading-levels><doc-toc-heading-levels>3</doc-toc-heading-levels><pdf-toc-heading-levels>3</pdf-toc-heading-levels></presentation-metadata></metanorma-extension>
      <boilerplate><copyright-statement>
      
      <clause id="_" inline-header="false" obligation="normative"><p id="_" anchor="boilerplate-year">Copyright © 2026 IEC, Geneva, Switzerland</p>
      
      <p id="_" anchor="boilerplate-message">All rights reserved. Unless otherwise specified, no part of this publication may be reproduced or utilized in any form or by any means, electronic or mechanical, including photocopying and microfilm, without permission in writing from either IEC or IEC’s member National Committee in the country of the requester. If you have any questions about IEC copyright or have an enquiry about obtaining additional rights to this publication, please contact the address below or your local IEC member National Committee for further information.</p>
      
      <p id="_" anchor="boilerplate-name">IEC Central Office</p>
      
      <p id="_" anchor="boilerplate-address" align="left">3, rue de Varembé<br/> CH-1211 Geneva 20<br/> Switzerland<br/> Tel.: +41 22 919 02 11<br/> <link target="mailto:info@iec.ch">info@iec.ch</link><br/> <link target="https://www.iec.ch">www.iec.ch</link></p>
      </clause>
      </copyright-statement>
      
      <legal-statement>
      
      <clause id="_" inline-header="false" obligation="normative"><ol id="_" type="arabic"><li><p id="_">The International Electrotechnical Commission (IEC) is a worldwide organization for standardization comprising all national electrotechnical committees (IEC National Committees). The object of IEC is to promote international co-operation on all questions concerning standardization in the electrical and electronic fields. To this end and in addition to other activities, IEC publishes International Standards, Technical Specifications, Technical Reports, Publicly Available Specifications (PAS) and Guides (hereafter referred to as “IEC Publication(s)”). Their preparation is entrusted to technical committees; any IEC National Committee interested in the subject dealt with may participate in this preparatory work. International, governmental and non-governmental organizations liaising with the IEC also participate in this preparation. IEC collaborates closely with the International Organization for Standardization (ISO) in accordance with conditions determined by agreement between the two organizations.</p>
      </li>
      <li><p id="_">The formal decisions or agreements of IEC on technical matters express, as nearly as possible, an international consensus of opinion on the relevant subjects since each technical committee has representation from all interested IEC National Committees.</p>
      </li>
      <li><p id="_">IEC Publications have the form of recommendations for international use and are accepted by IEC National Committees in that sense. While all reasonable efforts are made to ensure that the technical content of IEC Publications is accurate, IEC cannot be held responsible for the way in which they are used or for any misinterpretation by any end user.</p>
      </li>
      <li><p id="_">In order to promote international uniformity, IEC National Committees undertake to apply IEC Publications transparently to the maximum extent possible in their national and regional publications. Any divergence between any IEC Publication and the corresponding national or regional publication shall be clearly indicated in the latter.</p>
      </li>
      <li><p id="_">IEC itself does not provide any attestation of conformity. Independent certification bodies provide conformity assessment services and, in some areas, access to IEC marks of conformity. IEC is not responsible for any services carried out by independent certification bodies.</p>
      </li>
      <li><p id="_">All users should ensure that they have the latest edition of this publication.</p>
      </li>
      <li><p id="_">No liability shall attach to IEC or its directors, employees, servants or agents including individual experts and members of its technical committees and IEC National Committees for any personal injury, property damage or other damage of any nature whatsoever, whether direct or indirect, or for costs (including legal fees) and expenses arising out of the publication, use of, or reliance upon, this IEC Publication or any other IEC Publications.</p>
      </li>
      <li><p id="_">Attention is drawn to the Normative references cited in this publication. Use of the referenced publications is indispensable for the correct application of this publication.</p>
      </li>
      <li><p id="_">Attention is drawn to the possibility that some of the elements of this IEC Publication may be the subject of patent rights. IEC shall not be held responsible for identifying any or all such patent rights.</p>
      </li>
      </ol>
      </clause>
      </legal-statement>
      
      <feedback-statement>
      
      <clause id="_" inline-header="false" obligation="normative">
      <title id="_">About the IEC</title>
      <p id="_">The International Electrotechnical Commission (IEC) is the leading global organization that prepares and publishes International Standards for all electrical, electronic and related technologies.</p>
      </clause>
      
      <clause id="_" inline-header="false" obligation="normative">
      <title id="_">About IEC publications</title>
      <p id="_">The technical content of IEC publications is kept under constant review by the IEC. Please make sure that you have the latest edition, a corrigenda or an amendment might have been published.</p>
      </clause>
      
      <clause id="_" inline-header="false" obligation="normative"><clause id="_" inline-header="false" obligation="normative">
      <title id="_">IEC Catalogue — <link target="https://webstore.iec.ch/catalogue:">webstore.iec.ch/catalogue</link></title>
      <p id="_">The stand-alone application for consulting the entire bibliographical information on IEC International Standards, Technical Specifications, Technical Reports and other documents. Available for PC, Mac OS, Android Tablets and iPad.</p>
      </clause>
      
      <clause id="_" inline-header="false" obligation="normative">
      <title id="_">IEC publications search — <link target="https://www.iec.ch/searchpub:">www.iec.ch/searchpub</link></title>
      <p id="_">The advanced search enables to find IEC publications by a variety of criteria (reference number, text, technical committee,…​). It also gives information on projects, replaced and withdrawn publications.</p>
      </clause>
      
      <clause id="_" inline-header="false" obligation="normative">
      <title id="_">IEC Just Published — <link target="https://webstore.iec.ch/justpublished:">webstore.iec.ch/justpublished</link></title>
      <p id="_">Stay up to date on all new IEC publications. Just Published details all new publications released. Available online and also once a month by email.</p>
      </clause>
      
      <clause id="_" inline-header="false" obligation="normative">
      <title id="_">Electropedia — <link target="http://www.electropedia.org">www.electropedia.org</link></title>
      <p id="_">The world’s leading online dictionary of electronic and electrical terms containing more than 30 000 terms and definitions in English and French, with equivalent terms in 14 additional languages. Also known as the International Electrotechnical Vocabulary (IEV) online.</p>
      </clause>
      
      <clause id="_" inline-header="false" obligation="normative">
      <title id="_">IEC Glossary — <link target="http://std.iec.ch/glossary:">std.iec.ch/glossary</link></title>
      <p id="_">More than 55 000 electrotechnical terminology entries in English and French extracted from the Terms and Definitions clause of IEC publications issued since 2002. Some entries have been collected from earlier publications of IEC TC 37, 77, 86 and CISPR.</p>
      </clause>
      
      <clause id="_" inline-header="false" obligation="normative">
      <title id="_">IEC Customer Service Centre — <link target="https://webstore.iec.ch/csc:">webstore.iec.ch/csc</link></title>
      <p id="_">If you wish to give us your feedback on this publication or need further assistance, please contact the Customer Service Centre: <link target="mailto:csc@iec.ch">csc@iec.ch</link>.</p>
      </clause>
      </clause>
      </feedback-statement>
      </boilerplate><sections><ul id="_" anchor="id"><li><p id="_">First</p>
      </li>
      <li><p id="_">Second</p>
      <p id="_">entry1</p>
      
      <p id="_">entry2</p>
      </li>
      </ul>
      
      <ol id="_" anchor="id1"><li><p id="_">First</p>
      </li>
      <li><p id="_">Second</p>
      <ol id="_"><li><p id="_">Third</p>
      </li>
      <li><p id="_">Fourth</p>
      </li>
      </ol>
      </li>
      <li><p id="_">Fifth</p>
      </li>
      <li><p id="_">Sixth</p>
      </li>
      <li><p id="_">A</p>
      </li>
      <li><p id="_">B</p>
      <ol id="_"><li><p id="_">C</p>
      </li>
      <li><p id="_">D</p>
      <ol id="_"><li><p id="_">E</p>
      </li>
      <li><p id="_">F</p>
      <dl id="_"><dt>Notes1</dt>
      <dd/><dt>Notes</dt>
      <dd id="_"><p id="_">Note 1.</p>
      <p id="_">Note 2.</p>
      
      <p id="_">Note 3.</p>
      </dd>
      </dl>
      </li>
      </ol>
      </li>
      </ol>
      </li>
      </ol>
      
      
      </sections>
      </metanorma>
    OUTPUT
  end

  it "anchors lists and list items" do
    input = <<~INPUT
      #{ASCIIDOC_BLANK_HDR}
      [[id1]]
      * [[id2]] List item
      * Hello [[id3]] List item

    INPUT
    output = <<~OUTPUT
            #{@blank_hdr}
            <sections>
             <ul id="_" anchor="id1">
        <li id="_" anchor="id2">
          <p id="_">List item</p>
        </li>
        <li>
          <p id="_">Hello <bookmark id="_" anchor="id3"/> List item</p>
        </li>
      </ul>
      </sections>
      </metanorma>
    OUTPUT
    expect(strip_guid(Asciidoctor
      .convert(input, backend: :iec, header_footer: true)))
      .to be_xml_equivalent_to output
  end
end
