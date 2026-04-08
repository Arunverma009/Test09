import { LightningElement, track } from 'lwc';
import fetchVideos from '@salesforce/apex/YouTubeIntegration.fetchVideos';

export default class YouTubeAPI extends LightningElement {
    @track videos = [];
    @track nextPageToken = '';
    @track prevPageToken = '';
    @track error;
    @track searchTerm = '';
    @track pageHistory = []; 
    @track currentPageIndex = -1; 

    handleSearch() {
        const input = this.template.querySelector('[data-id="searchInput"]');
        if (!input || !input.value.trim()) {
            this.error = 'Please enter a search term';
            return;
        }
        
        this.searchTerm = input.value.trim();
  
        this.nextPageToken = '';
        this.prevPageToken = '';
        this.pageHistory = [''];
        this.currentPageIndex = 0;
        
        this.fetchData('');
    }

    handleNext() {
        if (this.nextPageToken) {
            
            if (this.currentPageIndex + 1 >= this.pageHistory.length) {
                this.pageHistory.push(this.nextPageToken);
            }
            this.currentPageIndex++;
            this.fetchData(this.nextPageToken);
        }
    }

    handlePrevious() {
        if (this.currentPageIndex > 0) {
            this.currentPageIndex--;
            const previousToken = this.pageHistory[this.currentPageIndex];
            this.fetchData(previousToken);
        }
    }

    fetchData(pageToken = '') {
    
        this.error = null;
        
        fetchVideos({ 
            searchTerm: this.searchTerm,
            pageToken: pageToken 
        })
        .then((result) => {
            const data = JSON.parse(result);
            
    
            this.videos = data.items.map((item) => ({
                id: item.id.videoId,
                title: item.snippet.title,
                embedUrl: `https://www.youtube.com/embed/${item.id.videoId}`,
                description: item.snippet.description,
                thumbnail: item.snippet.thumbnails.medium.url
            }));

        
            this.nextPageToken = data.nextPageToken || '';
        
            
            this.error = null;
            
            console.log('Current page index:', this.currentPageIndex);
            console.log('Page history:', this.pageHistory);
            console.log('Next token:', this.nextPageToken);
        })
        .catch((error) => {
            console.error('Error fetching videos:', error);
            this.error = error.body ? error.body.message : error.message;
            this.videos = [];
            this.nextPageToken = '';
        });
    }

 
    get isNextDisabled() {
        return !this.nextPageToken;
    }

    get isPrevDisabled() {
        return this.currentPageIndex <= 0;
    }

    get hasVideos() {
        return this.videos && this.videos.length > 0;
    }

    get currentPageNumber() {
        return this.currentPageIndex + 1;
    }

    handleKeyUp(event) {
        if (event.keyCode === 13) { 
            this.handleSearch();
        }
    }
}