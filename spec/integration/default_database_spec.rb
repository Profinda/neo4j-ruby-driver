# frozen_string_literal: true

# Requires Neo4j Enterprise (multiple databases).
RSpec.describe 'Driver default database' do
  let(:database) { 'default-database-spec' }
  let(:database_driver) { Neo4j::Driver::GraphDatabase.driver(uri, basic_auth_token, database: database) }

  def node_count(session_driver, **session_config)
    session_driver.session(**session_config) { |session| session.run('MATCH (n:Marker) RETURN count(n) AS c').single[:c] }
  end

  before do
    driver.session(database: 'system') { |session| session.run("CREATE DATABASE `#{database}` IF NOT EXISTS WAIT") }
  end

  after do
    database_driver.close
    driver.session(database: 'system') { |session| session.run("DROP DATABASE `#{database}` IF EXISTS WAIT") }
  end

  it 'runs sessions in the configured database' do
    database_driver.session { |session| session.run('CREATE (:Marker)') }

    expect([node_count(database_driver), node_count(driver)]).to eq([1, 0])
  end

  it 'lets a session override the configured database' do
    database_driver.session(database: 'neo4j') { |session| session.run('CREATE (:Marker)') }

    expect([node_count(database_driver), node_count(driver)]).to eq([0, 1])
  end
end
