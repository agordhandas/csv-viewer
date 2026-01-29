// CSV Table Renderer
(function() {
    'use strict';

    let scrollPosition = { x: 0, y: 0 };
    let currentData = null;

    // Initialize when DOM is ready
    document.addEventListener('DOMContentLoaded', init);

    function init() {
        // Set up message handler for Swift communication
        if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.csvViewer) {
            window.webkit.messageHandlers.csvViewer.postMessage({ type: 'ready' });
        }

        // Save scroll position before unload
        window.addEventListener('beforeunload', saveScrollPosition);

        // Listen for scroll events
        const container = document.getElementById('table-container');
        if (container) {
            container.addEventListener('scroll', function() {
                scrollPosition.x = container.scrollLeft;
                scrollPosition.y = container.scrollTop;
            });
        }
    }

    function saveScrollPosition() {
        if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.csvViewer) {
            window.webkit.messageHandlers.csvViewer.postMessage({
                type: 'scrollPosition',
                x: scrollPosition.x,
                y: scrollPosition.y
            });
        }
    }

    // Render table with CSV data
    window.renderTable = function(data) {
        currentData = data;
        const loading = document.getElementById('loading');
        const tableHead = document.getElementById('table-head');
        const tableBody = document.getElementById('table-body');
        const rowCount = document.getElementById('row-count');
        const colCount = document.getElementById('col-count');

        if (!data || !data.columns || !data.rows) {
            showError('Invalid data format');
            return;
        }

        // Clear existing content
        tableHead.innerHTML = '';
        tableBody.innerHTML = '';

        // Render headers
        const headerRow = document.createElement('tr');

        // Row number header
        const rowNumHeader = document.createElement('th');
        rowNumHeader.className = 'row-number-header';
        rowNumHeader.textContent = '#';
        headerRow.appendChild(rowNumHeader);

        data.columns.forEach(function(col) {
            const th = document.createElement('th');
            th.textContent = col;
            th.title = col;
            headerRow.appendChild(th);
        });
        tableHead.appendChild(headerRow);

        // Render body rows
        const fragment = document.createDocumentFragment();
        data.rows.forEach(function(row, rowIndex) {
            const tr = document.createElement('tr');
            tr.dataset.row = rowIndex;

            // Row number cell
            const rowNumCell = document.createElement('td');
            rowNumCell.className = 'row-number';
            rowNumCell.textContent = rowIndex + 1;
            tr.appendChild(rowNumCell);

            row.forEach(function(cell, colIndex) {
                const td = document.createElement('td');
                td.textContent = cell;
                td.title = cell;
                td.dataset.col = colIndex;
                tr.appendChild(td);
            });

            fragment.appendChild(tr);
        });
        tableBody.appendChild(fragment);

        // Update status bar
        rowCount.textContent = data.rows.length.toLocaleString() + ' rows';
        colCount.textContent = data.columns.length + ' columns';

        // Hide loading
        if (loading) {
            loading.classList.add('hidden');
        }

        // Restore scroll position
        if (data.scrollX !== undefined || data.scrollY !== undefined) {
            const container = document.getElementById('table-container');
            if (container) {
                container.scrollLeft = data.scrollX || 0;
                container.scrollTop = data.scrollY || 0;
            }
        }
    };

    // Show error message
    window.showError = function(message) {
        const loading = document.getElementById('loading');
        const error = document.getElementById('error');

        if (loading) {
            loading.classList.add('hidden');
        }

        if (error) {
            error.textContent = message;
            error.style.display = 'block';
        }
    };

    // Set zoom level
    window.setZoom = function(level) {
        document.body.style.fontSize = (13 * level) + 'px';
    };

    // Get current scroll position
    window.getScrollPosition = function() {
        const container = document.getElementById('table-container');
        if (container) {
            return {
                x: container.scrollLeft,
                y: container.scrollTop
            };
        }
        return { x: 0, y: 0 };
    };

    // Scroll to specific position
    window.scrollTo = function(x, y) {
        const container = document.getElementById('table-container');
        if (container) {
            container.scrollLeft = x;
            container.scrollTop = y;
        }
    };

    // Get selected text for copy
    window.getSelectedText = function() {
        return window.getSelection().toString();
    };

    // Show empty state
    window.showEmpty = function() {
        const loading = document.getElementById('loading');
        const tableContainer = document.getElementById('table-container');

        if (loading) {
            loading.classList.add('hidden');
        }

        if (tableContainer) {
            tableContainer.innerHTML = `
                <div class="empty-state">
                    <div class="icon">📄</div>
                    <div class="message">No data to display</div>
                </div>
            `;
        }
    };

})();
