/**
 * Created by kpoorman on 6/21/25.
 */

import {LightningElement, api} from 'lwc';

export default class PdfViewer extends LightningElement {
    @api fileId;
    @api heightInRem;

    get pdfHeight() {
        return 'height: ' + this.heightInRem + 'rem';
    }

    get url() {
        return '/sfc/servlet.shepherd/document/download/' + this.fileId;
    }
}