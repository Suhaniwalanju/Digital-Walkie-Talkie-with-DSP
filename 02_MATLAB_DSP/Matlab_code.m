function AudioFilteringGUI_2
% AUDIO FILTERING AND PERFORMANCE ANALYSIS GUI
% Features:
% 1. Load transmitter and receiver audio
% 2. Display selected audio filenames
% 3. Butterworth, Chebyshev, FIR and Moving Average filters
% 4. Hamming, Hanning, Blackman and Rectangular windows
% 5. Signal plots, frequency spectra and performance metrics
% 6. Audio playback, stop and save functions
% 7. Comparative analysis of eight FIR/IIR filter configurations
% 8. Metric plots, comparison table and CSV export
% 9. Project information window

clc;

%% DATA STORAGE
tx = [];
rx = [];
y = [];
FsTx = [];
FsRx = [];
Fs = [];
txFile = '';
rxFile = '';
filterName = '';
b = [];
a = [];
txAligned = [];
rxAligned = [];
yAligned = [];
time = [];
audioPlayer = [];
isProcessed = false;

%% CREATE MAIN WINDOW
fig = uifigure( ...
    'Name', 'Audio Filtering and Performance Analysis', ...
    'Position', [80 50 1250 820], ...
    'Color', [0.95 0.97 0.99]);

mainGrid = uigridlayout(fig, [5 4]);
mainGrid.RowHeight = {215, '1x', '1x', 165, 30};
mainGrid.ColumnWidth = {'1x', '1x', '1x', '1x'};
mainGrid.Padding = [12 12 12 12];
mainGrid.RowSpacing = 8;
mainGrid.ColumnSpacing = 8;

%% CONTROL PANEL
controlPanel = uipanel(mainGrid, ...
    'Title', 'Audio Controls and Filter Settings');
controlPanel.Layout.Row = 1;
controlPanel.Layout.Column = [1 4];

controlGrid = uigridlayout(controlPanel, [5 4]);
controlGrid.RowHeight = {32, 30, 32, 32, 32};
controlGrid.ColumnWidth = {'1x', '1x', '1x', '1x'};
controlGrid.Padding = [8 8 8 8];
controlGrid.RowSpacing = 5;
controlGrid.ColumnSpacing = 8;

%% ROW 1: LOAD AUDIO AND SELECT FILTER

loadTXButton = uibutton(controlGrid, 'push', ...
    'Text', 'Load Transmitter Audio', ...
    'ButtonPushedFcn', @loadTX);
loadTXButton.Layout.Row = 1;
loadTXButton.Layout.Column = 1;

loadRXButton = uibutton(controlGrid, 'push', ...
    'Text', 'Load Receiver Audio', ...
    'ButtonPushedFcn', @loadRX);
loadRXButton.Layout.Row = 1;
loadRXButton.Layout.Column = 2;

filterLabel = uilabel(controlGrid, ...
    'Text', 'Select Filter:');
filterLabel.Layout.Row = 1;
filterLabel.Layout.Column = 3;

filterDropdown = uidropdown(controlGrid, ...
    'Items', { ...
    'Butterworth Low-Pass Filter', ...
    'Butterworth High-Pass Filter', ...
    'IIR Butterworth Low-Pass Filter', ...
    'Chebyshev Type I Low-Pass Filter', ...
    'FIR Low-Pass Filter', ...
    'Hamming Window', ...
    'Hanning Window', ...
    'Blackman Window', ...
    'Rectangular Window', ...
    'Moving Average Filter'}, ...
    'Value', 'Butterworth Low-Pass Filter');
filterDropdown.Layout.Row = 1;
filterDropdown.Layout.Column = 4;

%% ROW 2: DISPLAY SELECTED FILENAMES

txFileLabel = uilabel(controlGrid, ...
    'Text', 'Transmitter: No file loaded', ...
    'FontSize', 10, ...
    'FontColor', [0.1 0.3 0.6], ...
    'HorizontalAlignment', 'left');

txFileLabel.Layout.Row = 2;
txFileLabel.Layout.Column = [1 2];

rxFileLabel = uilabel(controlGrid, ...
    'Text', 'Receiver: No file loaded', ...
    'FontSize', 10, ...
    'FontColor', [0.1 0.3 0.6], ...
    'HorizontalAlignment', 'left');

rxFileLabel.Layout.Row = 2;
rxFileLabel.Layout.Column = [3 4];

%% ROW 3: FILTER PARAMETERS

cutoffLabel = uilabel(controlGrid, ...
    'Text', 'Cutoff Frequency (Hz):');
cutoffLabel.Layout.Row = 3;
cutoffLabel.Layout.Column = 1;

cutoffField = uieditfield(controlGrid, 'numeric', ...
    'Value', 3500, ...
    'Limits', [1 Inf]);
cutoffField.Layout.Row = 3;
cutoffField.Layout.Column = 2;

orderLabel = uilabel(controlGrid, ...
    'Text', 'Filter Order:');
orderLabel.Layout.Row = 3;
orderLabel.Layout.Column = 3;

orderField = uieditfield(controlGrid, 'numeric', ...
    'Value', 4, ...
    'Limits', [1 20], ...
    'RoundFractionalValues', 'on');
orderField.Layout.Row = 3;
orderField.Layout.Column = 4;

%% ROW 4: PROCESSING AND PLAYBACK

applyButton = uibutton(controlGrid, 'push', ...
    'Text', 'Apply Filter and Analyze', ...
    'FontWeight', 'bold', ...
    'ButtonPushedFcn', @applyFilter);
applyButton.Layout.Row = 4;
applyButton.Layout.Column = 1;

playOriginalButton = uibutton(controlGrid, 'push', ...
    'Text', 'Play Original Receiver', ...
    'ButtonPushedFcn', @playOriginal);
playOriginalButton.Layout.Row = 4;
playOriginalButton.Layout.Column = 2;

playFilteredButton = uibutton(controlGrid, 'push', ...
    'Text', 'Play Filtered Audio', ...
    'ButtonPushedFcn', @playFiltered);
playFilteredButton.Layout.Row = 4;
playFilteredButton.Layout.Column = 3;

saveButton = uibutton(controlGrid, 'push', ...
    'Text', 'Save Filtered Audio', ...
    'ButtonPushedFcn', @saveAudio);
saveButton.Layout.Row = 4;
saveButton.Layout.Column = 4;

%% ROW 5: ADDITIONAL PROJECT FEATURES

comparisonButton = uibutton(controlGrid, 'push', ...
    'Text', 'Comparative Analysis', ...
    'FontWeight', 'bold', ...
    'ButtonPushedFcn', @openComparison);

comparisonButton.Layout.Row = 5;
comparisonButton.Layout.Column = [1 2];

aboutButton = uibutton(controlGrid, 'push', ...
    'Text', 'About / Project Information', ...
    'ButtonPushedFcn', @openAbout);

aboutButton.Layout.Row = 5;
aboutButton.Layout.Column = [3 4];

%% FOUR PLOT AREAS

txAxes = uiaxes(mainGrid);
txAxes.Layout.Row = 2;
txAxes.Layout.Column = [1 2];
title(txAxes, 'Transmitter Audio');
xlabel(txAxes, 'Time (seconds)');
ylabel(txAxes, 'Amplitude');
grid(txAxes, 'on');

rxAxes = uiaxes(mainGrid);
rxAxes.Layout.Row = 2;
rxAxes.Layout.Column = [3 4];
title(rxAxes, 'Original Receiver Audio');
xlabel(rxAxes, 'Time (seconds)');
ylabel(rxAxes, 'Amplitude');
grid(rxAxes, 'on');

filteredAxes = uiaxes(mainGrid);
filteredAxes.Layout.Row = 3;
filteredAxes.Layout.Column = [1 2];
title(filteredAxes, 'Filtered Receiver Audio');
xlabel(filteredAxes, 'Time (seconds)');
ylabel(filteredAxes, 'Amplitude');
grid(filteredAxes, 'on');

spectrumAxes = uiaxes(mainGrid);
spectrumAxes.Layout.Row = 3;
spectrumAxes.Layout.Column = [3 4];
title(spectrumAxes, 'Frequency Spectrum Comparison');
xlabel(spectrumAxes, 'Frequency (Hz)');
ylabel(spectrumAxes, 'Magnitude (dB)');
grid(spectrumAxes, 'on');

%% RESULTS TABLE

resultsTable = uitable(mainGrid);
resultsTable.Layout.Row = 4;
resultsTable.Layout.Column = [1 4];
resultsTable.ColumnName = {'Performance Metric', 'Value'};
resultsTable.ColumnEditable = [false false];
resultsTable.Data = cell(0, 2);

%% STATUS AND STOP BUTTON

statusLabel = uilabel(mainGrid, ...
    'Text', 'Load transmitter and receiver recordings to begin.', ...
    'FontWeight', 'bold');
statusLabel.Layout.Row = 5;
statusLabel.Layout.Column = [1 3];

stopButton = uibutton(mainGrid, 'push', ...
    'Text', 'Stop Audio', ...
    'ButtonPushedFcn', @stopAudio);
stopButton.Layout.Row = 5;
stopButton.Layout.Column = 4;

%% CALLBACK 1: LOAD TRANSMITTER AUDIO

    function loadTX(~, ~)

        [file, path] = uigetfile( ...
            {'*.wav;*.mp3;*.flac;*.m4a', 'Audio Files'}, ...
            'Select Transmitter Audio');

        if isequal(file, 0)
            return;
        end

        try
            [temp, tempFs] = audioread(fullfile(path, file));

            if isempty(temp)
                uialert(fig, 'The transmitter file is empty.', ...
                    'Invalid Audio');
                return;
            end

            if size(temp, 2) > 1
                temp = mean(temp, 2);
            end

            tx = double(temp(:));
            FsTx = tempFs;
            txFile = file;
            isProcessed = false;

            txFileLabel.Text = ['Transmitter: ' file];
            txFileLabel.Tooltip = fullfile(path, file);

            statusLabel.Text = ['Transmitter loaded: ' file];

        catch ME
            uialert(fig, ME.message, 'Audio Loading Error');
        end
    end

%% CALLBACK 2: LOAD RECEIVER AUDIO

    function loadRX(~, ~)

        [file, path] = uigetfile( ...
            {'*.wav;*.mp3;*.flac;*.m4a', 'Audio Files'}, ...
            'Select Receiver Audio');

        if isequal(file, 0)
            return;
        end

        try
            [temp, tempFs] = audioread(fullfile(path, file));

            if isempty(temp)
                uialert(fig, 'The receiver file is empty.', ...
                    'Invalid Audio');
                return;
            end

            if size(temp, 2) > 1
                temp = mean(temp, 2);
            end

            rx = double(temp(:));
            FsRx = tempFs;
            rxFile = file;
            isProcessed = false;

            rxFileLabel.Text = ['Receiver: ' file];
            rxFileLabel.Tooltip = fullfile(path, file);

            statusLabel.Text = ['Receiver loaded: ' file];

        catch ME
            uialert(fig, ME.message, 'Audio Loading Error');
        end
    end

%% CALLBACK 3: APPLY FILTER AND ANALYZE

    function applyFilter(~, ~)

        if isempty(tx) || isempty(rx)
            uialert(fig, ...
                'Please load both transmitter and receiver audio.', ...
                'Missing Audio');
            return;
        end

        isProcessed = false;

        try
            statusLabel.Text = 'Processing audio...';
            drawnow;

            % Use receiver sampling frequency
            Fs = FsRx;

            % Match transmitter sampling frequency
            txForAnalysis = tx;

            if FsTx ~= FsRx
                [p, q] = rat(FsRx/FsTx, 1e-10);
                txForAnalysis = resample(tx, p, q);
            end

            % Read filter settings
            cutoff = cutoffField.Value;
            filterOrder = round(orderField.Value);
            nyquistFreq = Fs/2;

            if cutoff <= 0 || cutoff >= nyquistFreq
                uialert(fig, ...
                    sprintf('Cutoff must be between 0 and %.2f Hz.', ...
                    nyquistFreq), 'Invalid Cutoff');

                statusLabel.Text = 'Invalid cutoff frequency.';
                return;
            end

            if filterOrder < 1 || filterOrder > 20
                uialert(fig, ...
                    'Filter order must be between 1 and 20.', ...
                    'Invalid Order');

                statusLabel.Text = 'Invalid filter order.';
                return;
            end

            %% DESIGN SELECTED FILTER

            switch filterDropdown.Value

                case 'Butterworth Low-Pass Filter'

                    [b, a] = butter(filterOrder, ...
                        cutoff/nyquistFreq, 'low');

                    filterName = 'Butterworth Low-Pass';

                case 'Butterworth High-Pass Filter'

                    [b, a] = butter(filterOrder, ...
                        cutoff/nyquistFreq, 'high');

                    filterName = 'Butterworth High-Pass';

                case 'IIR Butterworth Low-Pass Filter'

                    [b, a] = butter(filterOrder, ...
                        cutoff/nyquistFreq, 'low');

                    filterName = 'IIR Butterworth Low-Pass';

                case 'Chebyshev Type I Low-Pass Filter'

                    [b, a] = cheby1(filterOrder, 0.5, ...
                        cutoff/nyquistFreq, 'low');

                    filterName = 'Chebyshev Type I Low-Pass';

                case 'FIR Low-Pass Filter'

                    b = fir1(filterOrder, ...
                        cutoff/nyquistFreq, 'low');

                    a = 1;
                    filterName = 'FIR Low-Pass';

                case 'Hamming Window'

                    window = hamming(filterOrder + 1);

                    b = fir1(filterOrder, ...
                        cutoff/nyquistFreq, 'low', window);

                    a = 1;
                    filterName = 'Hamming Window FIR';

                case 'Hanning Window'

                    window = hann(filterOrder + 1);

                    b = fir1(filterOrder, ...
                        cutoff/nyquistFreq, 'low', window);

                    a = 1;
                    filterName = 'Hanning Window FIR';

                case 'Blackman Window'

                    window = blackman(filterOrder + 1);

                    b = fir1(filterOrder, ...
                        cutoff/nyquistFreq, 'low', window);

                    a = 1;
                    filterName = 'Blackman Window FIR';

                case 'Rectangular Window'

                    window = rectwin(filterOrder + 1);

                    b = fir1(filterOrder, ...
                        cutoff/nyquistFreq, 'low', window);

                    a = 1;
                    filterName = 'Rectangular Window FIR';

                case 'Moving Average Filter'

                    windowLength = max(2, filterOrder);

                    b = ones(1, windowLength)/windowLength;
                    a = 1;
                    filterName = 'Moving Average';

            end

            %% FILTER RECEIVER AUDIO ONLY

            tic;

            if length(rx) > ...
                    3*(max(length(a), length(b))-1)+1

                y = filtfilt(b, a, rx);

            else

                warning('Short recording: using ordinary filtering.');
                y = filter(b, a, rx);

            end

            executionTime = toc;

            %% ALIGN TRANSMITTER AND RECEIVER

            decimationFactor = max(1, floor(Fs/8000));

            txSmall = resample(txForAnalysis, ...
                1, decimationFactor);

            rxSmall = resample(rx, ...
                1, decimationFactor);

            n = min(length(txSmall), length(rxSmall));

            if n < 2
                uialert(fig, ...
                    'Recordings are too short to compare.', ...
                    'Comparison Error');

                statusLabel.Text = 'Recordings too short.';
                return;
            end

            txSmall = txSmall(1:n);
            rxSmall = rxSmall(1:n);

            maxLag = min( ...
                round(Fs/decimationFactor), n-1);

            [r, lags] = xcorr( ...
                txSmall, rxSmall, maxLag, 'coeff');

            [~, peakIndex] = max(abs(r));

            lag = lags(peakIndex)*decimationFactor;

            if lag >= 0
                txStart = 1 + lag;
                rxStart = 1;
            else
                txStart = 1;
                rxStart = 1 - lag;
            end

            if txStart > length(txForAnalysis) || ...
                    rxStart > length(rx)

                uialert(fig, ...
                    'Unable to align the recordings.', ...
                    'Alignment Error');

                statusLabel.Text = 'Unable to align recordings.';
                return;
            end

            commonLength = min( ...
                length(txForAnalysis)-txStart+1, ...
                length(rx)-rxStart+1);

            if commonLength < 2
                uialert(fig, ...
                    'Not enough overlapping audio to compare.', ...
                    'Alignment Error');

                statusLabel.Text = 'Insufficient audio overlap.';
                return;
            end

            txAligned = txForAnalysis( ...
                txStart:txStart+commonLength-1);

            rxAligned = rx( ...
                rxStart:rxStart+commonLength-1);

            yAligned = y( ...
                rxStart:rxStart+commonLength-1);

            time = (0:commonLength-1)'/Fs;

            %% CALCULATE PERFORMANCE METRICS

            errorSignal = txAligned - yAligned;

            MSE = mean(errorSignal.^2);

            if std(txAligned) > 0 && std(yAligned) > 0
                C = corrcoef(txAligned, yAligned);
                correlation = C(1,2);
            else
                correlation = NaN;
            end

            transmitterPower = mean(txAligned.^2);
            outputNoisePower = mean(errorSignal.^2);
            receiverPower = mean(rxAligned.^2);
            filteredPower = mean(yAligned.^2);

            if transmitterPower > 0 && outputNoisePower > 0

                comparisonSNR = 10*log10( ...
                    transmitterPower/outputNoisePower);

            elseif transmitterPower > 0

                comparisonSNR = Inf;

            else

                comparisonSNR = NaN;

            end

            %% PLOT TRANSMITTER AUDIO

            plot(txAxes, time, txAligned);

            title(txAxes, 'Transmitter Audio');
            xlabel(txAxes, 'Time (seconds)');
            ylabel(txAxes, 'Amplitude');
            grid(txAxes, 'on');

            %% PLOT ORIGINAL RECEIVER AUDIO

            plot(rxAxes, time, rxAligned);

            title(rxAxes, 'Original Receiver Audio');
            xlabel(rxAxes, 'Time (seconds)');
            ylabel(rxAxes, 'Amplitude');
            grid(rxAxes, 'on');

            %% PLOT FILTERED RECEIVER AUDIO

            plot(filteredAxes, time, yAligned);

            title(filteredAxes, ...
                ['Filtered Receiver - ' filterName]);

            xlabel(filteredAxes, 'Time (seconds)');
            ylabel(filteredAxes, 'Amplitude');
            grid(filteredAxes, 'on');

            %% FREQUENCY SPECTRUM COMPARISON

            N = commonLength;
            NFFT = 2^nextpow2(N);

            f = (0:NFFT/2)'*Fs/NFFT;

            TX = fft(txAligned, NFFT);
            RX = fft(rxAligned, NFFT);
            Y = fft(yAligned, NFFT);

            plot(spectrumAxes, f, ...
                20*log10(abs(TX(1:NFFT/2+1))+eps));

            hold(spectrumAxes, 'on');

            plot(spectrumAxes, f, ...
                20*log10(abs(RX(1:NFFT/2+1))+eps));

            plot(spectrumAxes, f, ...
                20*log10(abs(Y(1:NFFT/2+1))+eps));

            hold(spectrumAxes, 'off');

            legend(spectrumAxes, ...
                'Transmitter', ...
                'Receiver Before Filtering', ...
                'Receiver After Filtering', ...
                'Location', 'best');

            title(spectrumAxes, ...
                'Frequency Spectrum Comparison');

            xlabel(spectrumAxes, 'Frequency (Hz)');
            ylabel(spectrumAxes, 'Magnitude (dB)');
            grid(spectrumAxes, 'on');

            %% DISPLAY RESULTS TABLE

            resultsTable.Data = {
                'Selected Filter', filterName;
                'Transmitter File', txFile;
                'Receiver File', rxFile;
                'Sampling Frequency (Hz)', Fs;
                'Cutoff Frequency (Hz)', cutoff;
                'Filter Order', filterOrder;
                'Execution Time (s)', executionTime;
                'Mean Square Error (MSE)', MSE;
                'Correlation Coefficient', correlation;
                'Comparison SNR (dB)', comparisonSNR;
                'Output Error Power', outputNoisePower;
                'Transmitter Power', transmitterPower;
                'Receiver Power Before Filtering', receiverPower;
                'Receiver Power After Filtering', filteredPower;
                'Estimated Offset (s)', lag/Fs;
                'Aligned Duration (s)', commonLength/Fs;
                'Window Type', getWindowType(filterDropdown.Value)
                };

            isProcessed = true;

            statusLabel.Text = ...
                ['Completed: ' filterName ...
                ' | Receiver filtered only'];

        catch ME

            statusLabel.Text = 'Processing failed.';
            uialert(fig, ME.message, 'Processing Error');

        end
    end

%% CALLBACK 4: PLAY ORIGINAL RECEIVER

    function playOriginal(~, ~)

        if isempty(rx)
            uialert(fig, ...
                'Load receiver audio first.', ...
                'Missing Audio');
            return;
        end

        try
            stopCurrentPlayer();

            audioPlayer = audioplayer(rx, FsRx);
            play(audioPlayer);

            statusLabel.Text = ...
                'Playing original receiver audio.';

        catch ME
            uialert(fig, ME.message, 'Playback Error');
        end
    end

%% CALLBACK 5: PLAY FILTERED RECEIVER

    function playFiltered(~, ~)

        if ~isProcessed || isempty(y)
            uialert(fig, ...
                'Apply the filter before playing filtered audio.', ...
                'No Filtered Audio');
            return;
        end

        try
            stopCurrentPlayer();

            audioPlayer = audioplayer(y, Fs);
            play(audioPlayer);

            statusLabel.Text = ...
                'Playing filtered receiver audio.';

        catch ME
            uialert(fig, ME.message, 'Playback Error');
        end
    end

%% CALLBACK 6: STOP AUDIO

    function stopAudio(~, ~)

        stopCurrentPlayer();

        statusLabel.Text = 'Audio playback stopped.';
    end

%% CALLBACK 7: SAVE FILTERED AUDIO

    function saveAudio(~, ~)

        if ~isProcessed || isempty(y)
            uialert(fig, ...
                'Apply the filter before saving audio.', ...
                'No Filtered Audio');
            return;
        end

        [file, path] = uiputfile( ...
            '*.wav', ...
            'Save Filtered Receiver Audio', ...
            'Filtered_Receiver_Audio.wav');

        if isequal(file, 0)
            statusLabel.Text = 'Audio saving cancelled.';
            return;
        end

        try
            audiowrite(fullfile(path, file), y, Fs);

            statusLabel.Text = ...
                ['Saved filtered audio: ' file];

        catch ME
            uialert(fig, ME.message, 'Save Error');
        end
    end


%% CALLBACK 8: COMPARATIVE ANALYSIS OF THE EIGHT FILTER CONFIGURATIONS

    function openComparison(~, ~)

        if isempty(tx) || isempty(rx)
            uialert(fig, ...
                'Please load both transmitter and receiver audio first.', ...
                'Missing Audio');
            return;
        end

        try
            statusLabel.Text = 'Running comparative analysis...';
            drawnow;

            FsCompare = FsRx;
            nyquistCompare = FsCompare/2;
            cutoffCompare = cutoffField.Value;
            orderCompare = round(orderField.Value);

            % Validate the common filter settings.
            if isempty(FsCompare) || FsCompare <= 0
                error('Invalid receiver sampling frequency.');
            end

            if cutoffCompare <= 0 || cutoffCompare >= nyquistCompare
                error('Cutoff frequency must be between 0 and %.2f Hz.', ...
                    nyquistCompare);
            end

            if orderCompare < 1 || orderCompare > 20
                error('Filter order must be between 1 and 20.');
            end

            % Match transmitter sampling frequency to receiver.
            txCompare = tx;
            if FsTx ~= FsRx
                [pCompare, qCompare] = rat(FsRx/FsTx, 1e-10);
                txCompare = resample(tx, pCompare, qCompare);
            end

            % Estimate the alignment once, then use the same aligned
            % reference and receiver samples for all eight filters.
            decimationCompare = max(1, floor(FsCompare/8000));
            txSmallCompare = resample(txCompare, 1, decimationCompare);
            rxSmallCompare = resample(rx, 1, decimationCompare);

            nCompare = min(length(txSmallCompare), ...
                length(rxSmallCompare));

            if nCompare < 2
                error('Recordings are too short to compare.');
            end

            txSmallCompare = txSmallCompare(1:nCompare);
            rxSmallCompare = rxSmallCompare(1:nCompare);

            maxLagCompare = min( ...
                round(FsCompare/decimationCompare), nCompare-1);

            [corrValues, lagValues] = xcorr( ...
                txSmallCompare, rxSmallCompare, ...
                maxLagCompare, 'coeff');

            [~, peakCompare] = max(abs(corrValues));
            lagCompare = lagValues(peakCompare)*decimationCompare;

            if lagCompare >= 0
                txStartCompare = 1 + lagCompare;
                rxStartCompare = 1;
            else
                txStartCompare = 1;
                rxStartCompare = 1 - lagCompare;
            end

            if txStartCompare > length(txCompare) || ...
                    rxStartCompare > length(rx)
                error('Unable to align the transmitter and receiver recordings.');
            end

            commonLengthCompare = min( ...
                length(txCompare)-txStartCompare+1, ...
                length(rx)-rxStartCompare+1);

            if commonLengthCompare < 2
                error('Not enough overlapping audio to compare.');
            end

            txReferenceCompare = txCompare( ...
                txStartCompare:txStartCompare+commonLengthCompare-1);

            rxSegmentCompare = rx( ...
                rxStartCompare:rxStartCompare+commonLengthCompare-1);

            % The exact eight configurations confirmed for this project.
            compareFilterNames = {
                'Butterworth High-Pass'
                'Butterworth Low-Pass'
                'FIR Hamming'
                'FIR Hann'
                'FIR Blackman'
                'FIR Rectangular'
                'IIR Butterworth Low-Pass'
                'IIR Chebyshev Type I Low-Pass'
            };

            compareWindowTypes = {
                'Not applicable'
                'Not applicable'
                'Hamming'
                'Hann'
                'Blackman'
                'Rectangular'
                'Not applicable'
                'Not applicable'
            };

            numberCompare = numel(compareFilterNames);

            compareExecution = zeros(numberCompare,1);
            compareMSE = zeros(numberCompare,1);
            compareCorrelation = NaN(numberCompare,1);
            compareSNR = NaN(numberCompare,1);
            compareErrorPower = zeros(numberCompare,1);

            referencePowerCompare = mean(txReferenceCompare.^2);

            for kCompare = 1:numberCompare

                [bCompare, aCompare] = designComparisonFilter( ...
                    kCompare, orderCompare, cutoffCompare, ...
                    nyquistCompare);

                % Time the filtering operation, not filter design.
                timerCompare = tic;

                minLengthForFiltfilt = ...
                    3*(max(length(aCompare),length(bCompare))-1)+1;

                if length(rx) > minLengthForFiltfilt
                    filteredCompare = filtfilt(bCompare,aCompare,rx);
                else
                    % For short recordings use causal filtering.
                    filteredCompare = filter(bCompare,aCompare,rx);
                end

                compareExecution(kCompare) = toc(timerCompare);

                filteredSegmentCompare = filteredCompare( ...
                    rxStartCompare:rxStartCompare+commonLengthCompare-1);

                errorCompare = ...
                    txReferenceCompare - filteredSegmentCompare;

                compareMSE(kCompare) = mean(errorCompare.^2);
                compareErrorPower(kCompare) = mean(errorCompare.^2);

                if std(txReferenceCompare) > 0 && ...
                        std(filteredSegmentCompare) > 0
                    corrMatrixCompare = corrcoef( ...
                        txReferenceCompare, filteredSegmentCompare);
                    compareCorrelation(kCompare) = ...
                        corrMatrixCompare(1,2);
                end

                if referencePowerCompare > 0 && ...
                        compareErrorPower(kCompare) > 0
                    compareSNR(kCompare) = 10*log10( ...
                        referencePowerCompare/compareErrorPower(kCompare));
                elseif referencePowerCompare > 0
                    compareSNR(kCompare) = Inf;
                end
            end

            % Construct the table used by both the GUI and CSV export.
            comparisonResults = table( ...
                compareFilterNames, ...
                compareWindowTypes, ...
                repmat(cutoffCompare,numberCompare,1), ...
                repmat(orderCompare,numberCompare,1), ...
                compareExecution, ...
                compareMSE, ...
                compareCorrelation, ...
                compareSNR, ...
                compareErrorPower, ...
                'VariableNames', { ...
                'Filter', ...
                'Window_Type', ...
                'Cutoff_Hz', ...
                'Filter_Order', ...
                'Execution_Time_s', ...
                'MSE', ...
                'Correlation', ...
                'Comparison_SNR_dB', ...
                'Output_Error_Power'});

            % Build the comparative-analysis window.
            comparisonFig = uifigure( ...
                'Name','Comparative Filter Analysis', ...
                'Position',[60 35 1320 900], ...
                'Color',[0.95 0.97 0.99]);

            comparisonGrid = uigridlayout(comparisonFig,[5 2]);
            comparisonGrid.RowHeight = {38,165,'1x','1x','1x'};
            comparisonGrid.ColumnWidth = {'1x','1x'};
            comparisonGrid.Padding = [12 12 12 12];
            comparisonGrid.RowSpacing = 9;
            comparisonGrid.ColumnSpacing = 10;

            % Export button.
            exportButton = uibutton(comparisonGrid,'push', ...
                'Text','Export Comparison Results as CSV', ...
                'FontWeight','bold', ...
                'ButtonPushedFcn', ...
                @(src,event) exportComparisonCSV( ...
                comparisonFig,comparisonResults));
            exportButton.Layout.Row = 1;
            exportButton.Layout.Column = [1 2];

            % Comparison table includes the shared cutoff and order
            % in every row; the figure title also displays these settings.
            comparisonTable = uitable(comparisonGrid);
            comparisonTable.Layout.Row = 2;
            comparisonTable.Layout.Column = [1 2];
            comparisonTable.Data = comparisonResults;
            comparisonTable.ColumnEditable = false;
            comparisonTable.FontSize = 10;

            comparisonFig.Name = sprintf( ...
                'Comparative Filter Analysis | Cutoff %.1f Hz | Order %d', ...
                cutoffCompare,orderCompare);

            % Row 3: MSE and correlation.
            mseAxes = uiaxes(comparisonGrid);
            mseAxes.Layout.Row = 3;
            mseAxes.Layout.Column = 1;
            bar(mseAxes,compareMSE);
            title(mseAxes,'Mean Square Error (MSE)');
            ylabel(mseAxes,'MSE');
            grid(mseAxes,'on');
            setComparisonAxisLabels(mseAxes,compareFilterNames);

            correlationAxes = uiaxes(comparisonGrid);
            correlationAxes.Layout.Row = 3;
            correlationAxes.Layout.Column = 2;
            bar(correlationAxes,compareCorrelation);
            title(correlationAxes,'Correlation Coefficient');
            ylabel(correlationAxes,'Correlation');
            ylim(correlationAxes,[-1 1]);
            grid(correlationAxes,'on');
            setComparisonAxisLabels(correlationAxes,compareFilterNames);

            % Row 4: SNR and execution time.
            snrAxes = uiaxes(comparisonGrid);
            snrAxes.Layout.Row = 4;
            snrAxes.Layout.Column = 1;
            snrPlotCompare = compareSNR;
            snrPlotCompare(~isfinite(snrPlotCompare)) = NaN;
            bar(snrAxes,snrPlotCompare);
            title(snrAxes,'Comparison SNR');
            ylabel(snrAxes,'SNR (dB)');
            grid(snrAxes,'on');
            setComparisonAxisLabels(snrAxes,compareFilterNames);

            timeAxes = uiaxes(comparisonGrid);
            timeAxes.Layout.Row = 4;
            timeAxes.Layout.Column = 2;
            bar(timeAxes,compareExecution);
            title(timeAxes,'Execution Time');
            ylabel(timeAxes,'Seconds');
            grid(timeAxes,'on');
            setComparisonAxisLabels(timeAxes,compareFilterNames);

            % Row 5: output error power.
            errorAxes = uiaxes(comparisonGrid);
            errorAxes.Layout.Row = 5;
            errorAxes.Layout.Column = [1 2];
            bar(errorAxes,compareErrorPower);
            title(errorAxes,'Output Error Power');
            ylabel(errorAxes,'Power');
            grid(errorAxes,'on');
            setComparisonAxisLabels(errorAxes,compareFilterNames);

            statusLabel.Text = ...
                'Comparative analysis completed successfully.';

        catch ME
            statusLabel.Text = 'Comparative analysis failed.';
            uialert(fig,ME.message,'Comparative Analysis Error');
        end
    end

%% CALLBACK 9: ABOUT / PROJECT INFORMATION

    function openAbout(~, ~)

        aboutFig = uifigure( ...
            'Name','About the Project', ...
            'Position',[300 200 680 520], ...
            'Color',[0.95 0.97 0.99]);

        aboutGrid = uigridlayout(aboutFig,[2 1]);
        aboutGrid.RowHeight = {55,'1x'};
        aboutGrid.Padding = [20 20 20 20];

        heading = uilabel(aboutGrid, ...
            'Text','Wireless Walkie-Talkie Audio Enhancement', ...
            'FontSize',19, ...
            'FontWeight','bold', ...
            'HorizontalAlignment','center');
        heading.Layout.Row = 1;

        projectText = uitextarea(aboutGrid, ...
            'Editable','off', ...
            'FontSize',13);
        projectText.Layout.Row = 2;

        projectText.Value = {
            'PROJECT OBJECTIVE'
            ' '
            'To develop a hardware-based wireless audio communication system and evaluate digital signal processing techniques for improving received speech quality.'
            ' '
            'HARDWARE SETUP'
            ' '
            '1. Two Arduino Uno boards - transmitter and receiver controllers'
            '2. Two nRF24L01 modules - wireless communication'
            '3. MAX9814 - microphone and audio preamplifier'
            '4. PAM8403 audio amplifier with volume potentiometer'
            '5. 12 W, 8 Ohm speaker - audio output'
            ' '
            'SOFTWARE AND TOOLS'
            ' '
            'MATLAB - audio filtering, visualization and performance analysis'
            ' '
            'FILTERING TECHNIQUES'
            ' '
            'FIR - Hamming, Hann, Blackman and Rectangular windows'
            'IIR - Butterworth and Chebyshev Type I'
            'High-pass and low-pass filtering'
            ' '
            'PERFORMANCE PARAMETERS'
            ' '
            'Mean Square Error (MSE)'
            'Correlation Coefficient'
            'Comparison SNR'
            'Output Error Power'
            'Execution Time'
        };
    end

%% CALLBACK 10: EXPORT COMPARISON RESULTS AS CSV

    function exportComparisonCSV(comparisonFig,comparisonResults)

        [file,path] = uiputfile( ...
            '*.csv', ...
            'Save Comparative Analysis', ...
            'Filter_Comparison_Results.csv');

        if isequal(file,0)
            return;
        end

        try
            writetable(comparisonResults,fullfile(path,file));

            uialert(comparisonFig, ...
                'Comparison results exported successfully.', ...
                'CSV Export Complete');
        catch ME
            uialert(comparisonFig,ME.message,'CSV Export Error');
        end
    end

%% HELPER: DESIGN THE EIGHT COMPARISON FILTERS

    function [bCompare,aCompare] = designComparisonFilter( ...
            filterIndex,filterOrderCompare,cutoffCompare,nyquistCompare)

        normalizedCutoffCompare = cutoffCompare/nyquistCompare;

        switch filterIndex
            case 1
                [bCompare,aCompare] = butter( ...
                    filterOrderCompare,normalizedCutoffCompare,'high');

            case 2
                [bCompare,aCompare] = butter( ...
                    filterOrderCompare,normalizedCutoffCompare,'low');

            case 3
                win = hamming(filterOrderCompare+1);
                bCompare = fir1(filterOrderCompare, ...
                    normalizedCutoffCompare,'low',win);
                aCompare = 1;

            case 4
                win = hann(filterOrderCompare+1);
                bCompare = fir1(filterOrderCompare, ...
                    normalizedCutoffCompare,'low',win);
                aCompare = 1;

            case 5
                win = blackman(filterOrderCompare+1);
                bCompare = fir1(filterOrderCompare, ...
                    normalizedCutoffCompare,'low',win);
                aCompare = 1;

            case 6
                win = rectwin(filterOrderCompare+1);
                bCompare = fir1(filterOrderCompare, ...
                    normalizedCutoffCompare,'low',win);
                aCompare = 1;

            case 7
                [bCompare,aCompare] = butter( ...
                    filterOrderCompare,normalizedCutoffCompare,'low');

            case 8
                [bCompare,aCompare] = cheby1( ...
                    filterOrderCompare,0.5, ...
                    normalizedCutoffCompare,'low');

            otherwise
                error('Unknown comparison filter index.');
        end
    end

%% HELPER: LABEL COMPARISON GRAPH AXES

    function setComparisonAxisLabels(ax,filterLabels)

        ax.XTick = 1:numel(filterLabels);
        ax.XTickLabel = filterLabels;
        ax.XTickLabelRotation = 25;
        ax.FontSize = 8;
    end


%% HELPER: STOP EXISTING PLAYER

    function stopCurrentPlayer()

        if ~isempty(audioPlayer)
            try
                stop(audioPlayer);
            catch
            end

            audioPlayer = [];
        end
    end

    function windowName = getWindowType(selectedFilter)

        switch selectedFilter
            case 'Hamming Window'
                windowName = 'Hamming';

            case 'Hanning Window'
                windowName = 'Hann (Hanning)';

            case 'Blackman Window'
                windowName = 'Blackman';

            case 'Rectangular Window'
                windowName = 'Rectangular';

            case 'FIR Low-Pass Filter'
                windowName = 'Default FIR window';

            otherwise
                windowName = 'Not applicable';
        end
    end
end