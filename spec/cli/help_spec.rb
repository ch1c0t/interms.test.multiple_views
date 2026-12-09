require_relative 'helper'

describe 'cli' do
  it 'prints a useful help message' do
    stdout, = cli '--help'
    expect(stdout).to include('multi-view TUI')
    expect(stdout).to include('Ctrl+Space')
  end

  it 'prints the application version' do
    stdout, = cli '--version'
    expect(stdout.strip).to eq('0.1.0')
  end
end
