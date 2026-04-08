import { LightningElement, track } from 'lwc';
import amorMethod from '@salesforce/apex/AmortizationSchedule.getScheduleDoc';
import jsPDFResource from '@salesforce/resourceUrl/jsPDFResource';
import jsPDFResourceAutoTable from '@salesforce/resourceUrl/jsPDFResourceAutoTable';
import {loadScript} from 'lightning/platformResourceLoader';

export default class Amortization extends LightningElement {
    loanAmount;
    roi;
    tenure;

    @track dataList = [];
    @track paginatedData = [];
    @track isLoading = false;

    showTable = false;
    currentPage = 1;
    pageSize = 12; // Records per page
    totalPages = 0;
    jsPDFInitialized = false;
    
    column = [
        { label: 'S.No', fieldName: 'index', type: 'integer' },
        { label: 'EMI', fieldName: 'emi', type: 'decimal' },
        { label: 'Interest Paid', fieldName: 'interestPaid', type: 'decimal' },
        { label: 'Principal', fieldName: 'principalPaid', type: 'decimal' },
        { label: 'PrincipalOutstanding', fieldName: 'principalOutStanding', type: 'decimal' }
    ];

    get isPreviousDisabled() {
        return this.currentPage === 1;
    }

    get isNextDisabled() {
        return this.currentPage === this.totalPages;
    }
    
    renderedCallback() {
        if (this.jsPDFInitialized) {
            return;
        }
        this.jsPDFInitialized = true;
        
        // Load jsPDF first, then autoTable plugin
        loadScript(this, jsPDFResource)
            .then(() => {
                console.log('jsPDF loaded successfully');
                return loadScript(this, jsPDFResourceAutoTable);
            })
            .then(() => {
                console.log('jsPDF AutoTable plugin loaded successfully');
                
            })
            .catch(error => {
                console.error('Error loading jsPDF libraries:', error);
            });
    }

    handleChange(event) {
        if (event.target.name === 'firstInput') {
            this.loanAmount = event.target.value;
        }
        if (event.target.name === 'secondInput') {
            this.roi = event.target.value;
        }
        if (event.target.name === 'thirdInput') {
            this.tenure = event.target.value;
        }
    }

    handleClick() {
        this.isLoading = true;
        this.showTable = false;

        setTimeout(() => {
            amorMethod({
                roi: this.roi,
                loanAmount: this.loanAmount,
                tenure: this.tenure
            })
                .then(result => {
                    console.log('Apex method result:', result); // Debug log
                    this.dataList = result;
                    this.totalPages = Math.ceil(this.dataList.length / this.pageSize);
                    this.currentPage = 1;
                    this.updatePaginatedData();
                    this.showTable = true;
                })
                .catch(error => {
                    this.dataList = [];
                    console.error('Error calling apex method:', error);
                })
                .finally(() => {
                    this.isLoading = false;
                });
        }, 2000);
    }

    updatePaginatedData() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.paginatedData = this.dataList.slice(start, end);
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updatePaginatedData();
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updatePaginatedData();
        }
    }

    generatePDF() {
        // Check if data exists
        if (!this.dataList || this.dataList.length === 0) {
            console.error('No data available for PDF generation');
            console.log('this.data',this.dataList );
            alert('Please generate the amortization schedule first before downloading PDF.');
            return;
        }

        // Check if jsPDF is loaded
        if (!window.jspdf || !window.jspdf.jsPDF) {
            console.error('jsPDF is not loaded');
            alert('PDF library is not loaded. Please try again.');
            return;
        }

        try {
            const { jsPDF } = window.jspdf;
            const doc = new jsPDF();

            // Add title with consistent font
            doc.setFontSize(18);
            doc.setFont('helvetica', 'bold');
            doc.text('Amortization Schedule', 105, 15, { align: 'center' });

            // Add loan details with consistent formatting
            doc.setFontSize(12);
            doc.setFont('helvetica', 'normal');
            doc.text(`Loan Amount: ${Number(this.loanAmount).toLocaleString('en-IN')}`, 10, 30);
            doc.text(`Rate of Interest: ${this.roi}%`, 10, 40);
            doc.text(`Tenure: ${this.tenure} months`, 10, 50);

            // Prepare table data with better formatting
            const headers = ['S.No', 'EMI', 'Interest Paid', 'Principal', 'Principal Outstanding'];
            const data = this.dataList.map(item => [
                item.index || '',
                item.emi ? Number(item.emi).toLocaleString('en-IN', {minimumFractionDigits: 2, maximumFractionDigits: 2}) : '',
                item.interestPaid ? Number(item.interestPaid).toLocaleString('en-IN', {minimumFractionDigits: 2, maximumFractionDigits: 2}) : '',
                item.principalPaid ? Number(item.principalPaid).toLocaleString('en-IN', {minimumFractionDigits: 2, maximumFractionDigits: 2}) : '',
                item.principalOutStanding ? Number(item.principalOutStanding).toLocaleString('en-IN', {minimumFractionDigits: 2, maximumFractionDigits: 2}) : ''
            ]);

            console.log('Table data for PDF:', data); // Debug log

            // Use autoTable to create the table
            doc.autoTable({
                head: [headers],
                body: data,
                startY: 60,
                theme: 'grid',
                styles: { 
                    fontSize: 9, 
                    cellPadding: 4,
                    halign: 'center',
                    valign: 'middle',
                    overflow: 'linebreak',
                    cellWidth: 'wrap',
                    font: 'helvetica'
                },
                headStyles: { 
                    fillColor: [66, 139, 202], 
                    textColor: 255, 
                    fontStyle: 'bold',
                    fontSize: 10,
                    halign: 'center',
                    font: 'helvetica'
                },
                alternateRowStyles: { 
                    fillColor: [245, 245, 245] 
                },
                columnStyles: {
                    0: { halign: 'center', cellWidth: 25 }, // S.No - increased width
                    1: { halign: 'right', cellWidth: 38 },  // EMI - increased width
                    2: { halign: 'right', cellWidth: 38 },  // Interest Paid - increased width
                    3: { halign: 'right', cellWidth: 38 },  // Principal - increased width
                    4: { halign: 'right', cellWidth: 48 }   // Principal Outstanding - increased width
                },
                margin: { top: 60, left: 8, right: 8 }, // Reduced margins to give more space
                tableWidth: 'auto',
                didDrawPage: function (data) {
                    // Add page numbers with consistent font
                    const pageCount = doc.internal.getNumberOfPages();
                    const pageSize = doc.internal.pageSize;
                    const pageHeight = pageSize.height ? pageSize.height : pageSize.getHeight();
                    doc.setFontSize(10);
                    doc.setFont('helvetica', 'normal');
                    doc.text('Page ' + data.pageNumber + ' of ' + pageCount, 
                           data.settings.margin.left, pageHeight - 10);
                }
            });

            // Save the PDF
            doc.save('AmortizationSchedule.pdf');
            console.log('PDF generated successfully');

        } catch (error) {
            console.error('Error generating PDF:', error);
            alert('Error generating PDF: ' + error.message);
        }
    }
}